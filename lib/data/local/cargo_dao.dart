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
    final rows = await _db.query('cargos', where: 'id = ?', whereArgs: [id]);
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
