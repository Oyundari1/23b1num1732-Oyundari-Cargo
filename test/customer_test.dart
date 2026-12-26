import 'package:cargo/core/cargo_rules.dart';
import 'package:cargo/data/local/app_database.dart';
import 'package:cargo/data/local/cargo_dao.dart';
import 'package:cargo/data/local/user_dao.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/cargo_status.dart';
import 'package:cargo/providers/cargo_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late CargoDao dao;
  late AppUser bat;
  late int id;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await openAppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    dao = CargoDao(db);
    bat = await UserDao(db)
        .register(name: 'Бат', phone: '99112233', password: 'secret1');
    id = await dao.add(
      userId: bat.id,
      trackCode: 'TEST12345',
      description: 'Гутал',
    );
  });

  tearDown(() => db.close());

  Future<void> setRow(int cargoId, CargoStatus status, int price) => db.update(
    'cargos',
    {'status': status.name, 'price': price},
    where: 'id = ?',
    whereArgs: [cargoId],
  );

  test('бусдын ачааг устгаж болохгүй', () async {
    await expectLater(
      dao.delete(id: id, userId: bat.id + 1),
      throwsA(isA<CargoRuleException>()),
    );
  });

  test('агуулахад ирсэн ачааг засах, устгахгүй', () async {
    await setRow(id, CargoStatus.arrivedWarehouse, 3000);
    await expectLater(
      dao.update(
        id: id,
        userId: bat.id,
        trackCode: 'NEW12345',
        description: 'x',
      ),
      throwsA(isA<CargoRuleException>()),
    );
    await expectLater(
      dao.delete(id: id, userId: bat.id),
      throwsA(isA<CargoRuleException>()),
    );
  });

  test('устгахад түүх хамт устна', () async {
    await dao.delete(id: id, userId: bat.id);
    expect(await dao.historyOf(id), isEmpty);
  });

  test('нийт төлбөрт олгосон ачаа орохгүй', () async {
    final second = await dao.add(
      userId: bat.id,
      trackCode: 'TEST67890',
      description: 'Цүнх',
    );
    await setRow(id, CargoStatus.arrivedUb, 6250);
    await setRow(second, CargoStatus.delivered, 3000);

    final provider = CargoProvider(dao)..bind(bat);
    await provider.load();
    expect(provider.items, hasLength(2));
    expect(provider.totalDue, 6250);
  });
}
