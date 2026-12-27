import 'package:sqflite/sqflite.dart';

import '../../core/cargo_rules.dart';
import '../../core/validators.dart';
import '../../models/cargo.dart';
import '../../models/cargo_status.dart';

class CargoDao {
  CargoDao(this._db);
  final Database _db;

  Future<int> add({
    required int userId,
    required String trackCode,
    required String description,
  }) {
    final now = DateTime.now().toIso8601String();
    return _guardUnique(
      () => _db.transaction((txn) async {
        final id = await txn.insert('cargos', {
          'user_id': userId,
          'track_code': normalizeTrackCode(trackCode),
          'description': description.trim(),
          'status': CargoStatus.registered.name,
          'created_at': now,
        });
        await txn.insert('status_history', {
          'cargo_id': id,
          'status': CargoStatus.registered.name,
          'created_at': now,
        });
        return id;
      }),
    );
  }

  Future<void> update({
    required int id,
    required int userId,
    required String trackCode,
    required String description,
  }) async {
    final count = await _guardUnique(
      () => _db.update(
        'cargos',
        {
          'track_code': normalizeTrackCode(trackCode),
          'description': description.trim(),
        },
        where: 'id = ? AND user_id = ? AND status = ?',
        whereArgs: [id, userId, CargoStatus.registered.name],
      ),
    );
    if (count == 0) {
      throw const CargoRuleException('Энэ ачааг засах боломжгүй');
    }
  }

  Future<void> delete({required int id, required int userId}) async {
    final count = await _db.delete(
      'cargos',
      where: 'id = ? AND user_id = ? AND status = ?',
      whereArgs: [id, userId, CargoStatus.registered.name],
    );
    if (count == 0) {
      throw const CargoRuleException('Энэ ачааг устгах боломжгүй');
    }
  }

  // Зөвхөн тухайн хэрэглэгчийн ачаа
  Future<List<Cargo>> forUser(int userId) async {
    final rows = await _db.query(
      'cargos',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(Cargo.fromMap).toList();
  }

  Future<Cargo?> findById(int id) async {
    final rows = await _db.rawQuery(
      '''
      SELECT c.*, u.name AS owner_name, u.phone AS owner_phone
      FROM cargos c JOIN users u ON u.id = c.user_id
      WHERE c.id = ?''',
      [id],
    );
    return rows.isEmpty ? null : Cargo.fromMap(rows.first);
  }

  Future<List<StatusEvent>> historyOf(int cargoId) async {
    final rows = await _db.query(
      'status_history',
      where: 'cargo_id = ?',
      whereArgs: [cargoId],
      orderBy: 'id',
    );
    return rows.map(StatusEvent.fromMap).toList();
  }

  // Админ: трак код эсвэл утсаар хайж, төлвөөр шүүнэ
  Future<List<Cargo>> search({String query = '', CargoStatus? status}) {
    final where = <String>[];
    final args = <Object>[];
    final q = normalizeTrackCode(query);
    if (q.isNotEmpty) {
      where.add('(instr(c.track_code, ?) > 0 OR instr(u.phone, ?) > 0)');
      args.addAll([q, q]);
    }
    if (status != null) {
      where.add('c.status = ?');
      args.add(status.name);
    }
    final condition = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    return _db
        .rawQuery('''
      SELECT c.*, u.name AS owner_name, u.phone AS owner_phone
      FROM cargos c JOIN users u ON u.id = c.user_id
      $condition
      ORDER BY c.created_at DESC, c.id DESC''', args)
        .then((rows) => rows.map(Cargo.fromMap).toList());
  }

  // Төлөв тус бүрд хэдэн ачаа байгаа
  Future<Map<CargoStatus, int>> countByStatus() async {
    final rows = await _db.rawQuery(
      'SELECT status, COUNT(*) AS n FROM cargos GROUP BY status',
    );
    return {
      for (final row in rows)
        CargoStatus.values.byName(row['status'] as String): row['n'] as int,
    };
  }

  // Зөвхөн Агуулахад ирсэн төлөвт. Үнэ автоматаар бодогдоно
  Future<void> setWeight(int id, double weightKg) async {
    if (!(weightKg > 0 && weightKg <= maxWeightKg)) {
      throw const CargoRuleException('Жин 0-ээс их, 1000 кг хүртэл байна');
    }
    final count = await _db.update(
      'cargos',
      {'weight_kg': weightKg, 'price': calculatePrice(weightKg)},
      where: 'id = ? AND status = ?',
      whereArgs: [id, CargoStatus.arrivedWarehouse.name],
    );
    if (count == 0) {
      throw const CargoRuleException(
        'Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ',
      );
    }
  }

  // Төлөв ба түүхийг нэг transaction-д бичнэ
  Future<void> advance(int id) => _db.transaction((txn) async {
    final rows = await txn.query('cargos', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) throw const CargoRuleException('Ачаа олдсонгүй');
    final cargo = Cargo.fromMap(rows.first);
    final next = advanceStatus(cargo.status, weightKg: cargo.weightKg);
    await txn.update(
      'cargos',
      {'status': next.name},
      where: 'id = ?',
      whereArgs: [id],
    );
    await txn.insert('status_history', {
      'cargo_id': id,
      'status': next.name,
      'created_at': DateTime.now().toIso8601String(),
    });
  });

  // Давхар трак кодын алдааг ойлгомжтой мессеж болгоно
  Future<T> _guardUnique<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const CargoRuleException('Энэ трак код бүртгэлтэй байна');
      }
      rethrow;
    }
  }
}
