import 'package:sqflite/sqflite.dart';

import '../../core/cargo_rules.dart';
import '../../core/password_hasher.dart';
import '../../models/app_user.dart';

class UserDao {
  UserDao(this._db);
  final Database _db;

  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final salt = createSalt();
    try {
      final id = await _db.insert('users', {
        'name': name.trim(),
        'phone': phone.trim(),
        'password_hash': hashPassword(password, salt),
        'salt': salt,
        'role': UserRole.customer.name,
      });
      return AppUser(
        id: id,
        name: name.trim(),
        phone: phone.trim(),
        role: UserRole.customer,
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const CargoRuleException('Энэ утас бүртгэлтэй байна');
      }
      rethrow;
    }
  }

  // Утас эсвэл нууц үг буруу бол null
  Future<AppUser?> login(String phone, String password) async {
    final rows = await _db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone.trim()],
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    final hash = hashPassword(password, row['salt'] as String);
    return hash == row['password_hash'] ? AppUser.fromMap(row) : null;
  }

  Future<AppUser?> findById(int id) async {
    final rows = await _db.query('users', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }
}
