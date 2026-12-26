import 'package:cargo/core/cargo_rules.dart';
import 'package:cargo/data/local/app_database.dart';
import 'package:cargo/data/local/cargo_dao.dart';
import 'package:cargo/data/local/user_dao.dart';
import 'package:cargo/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late UserDao users;
  late CargoDao cargos;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await openAppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    users = UserDao(db);
    cargos = CargoDao(db);
  });

  tearDown(() => db.close());

  Future<AppUser> addUser(String phone) =>
      users.register(name: 'Бат', phone: phone, password: 'secret1');

  test('админ бэлэн, буруу нууц үг null', () async {
    final admin = await users.login(adminPhone, adminPassword);
    expect(admin?.isAdmin, isTrue);
    expect(await users.login(adminPhone, 'wrong123'), isNull);
  });

  test('шинэ хүн customer, нууц үг ил биш', () async {
    final user = await addUser('99112233');
    expect(user.role, UserRole.customer);
    final rows = await db.query('users', where: 'id = ?', whereArgs: [user.id]);
    expect(rows.first.values, isNot(contains('secret1')));
  });

  test('давхар утас алдаа өгнө', () async {
    await addUser('99112233');
    await expectLater(addUser('99112233'), throwsA(isA<CargoRuleException>()));
  });

  test('ачаа түүхтэй үүснэ, зөвхөн эзэнд харагдана', () async {
    final bat = await addUser('99112233');
    final saraa = await addUser('88112233');
    final id = await cargos.add(
      userId: bat.id,
      trackCode: 'test12345',
      description: 'Гутал',
    );
    expect((await cargos.forUser(bat.id)).single.trackCode, 'TEST12345');
    expect(await cargos.forUser(saraa.id), isEmpty);
    expect(await cargos.historyOf(id), hasLength(1));
  });

  test('давхар трак код алдаа өгнө', () async {
    final bat = await addUser('99112233');
    await cargos.add(
      userId: bat.id,
      trackCode: 'TEST12345',
      description: 'Гутал',
    );
    await expectLater(
      cargos.add(userId: bat.id, trackCode: 'test12345', description: 'Цүнх'),
      throwsA(isA<CargoRuleException>()),
    );
  });
}
