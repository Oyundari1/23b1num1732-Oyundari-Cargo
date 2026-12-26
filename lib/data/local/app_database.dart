import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/password_hasher.dart';
import '../../models/app_user.dart';

const adminPhone = '99000000';
const adminPassword = 'admin123';

Future<Database> openAppDatabase({
  DatabaseFactory? factory,
  String? path,
}) async {
  final f = factory ?? databaseFactory;
  final dbPath = path ?? p.join(await f.getDatabasesPath(), 'cargo.db');
  return f.openDatabase(
    dbPath,
    options: OpenDatabaseOptions(
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await _createTables(db);
        await _insertAdmin(db);
      },
    ),
  );
}

Future<void> _createTables(Database db) async {
  await db.execute('''
    CREATE TABLE users(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      phone TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      salt TEXT NOT NULL,
      role TEXT NOT NULL
    )''');
  await db.execute('''
    CREATE TABLE cargos(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL REFERENCES users(id),
      track_code TEXT NOT NULL UNIQUE,
      description TEXT NOT NULL,
      status TEXT NOT NULL,
      weight_kg REAL,
      price INTEGER,
      created_at TEXT NOT NULL
    )''');
  await db.execute('''
    CREATE TABLE status_history(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      cargo_id INTEGER NOT NULL REFERENCES cargos(id) ON DELETE CASCADE,
      status TEXT NOT NULL,
      created_at TEXT NOT NULL
    )''');
}

Future<void> _insertAdmin(Database db) async {
  final salt = createSalt();
  await db.insert('users', {
    'name': 'Админ',
    'phone': adminPhone,
    'password_hash': hashPassword(adminPassword, salt),
    'salt': salt,
    'role': UserRole.admin.name,
  });
}
