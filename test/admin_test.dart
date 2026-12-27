import 'package:cargo/core/cargo_rules.dart';
import 'package:cargo/data/local/app_database.dart';
import 'package:cargo/data/local/cargo_dao.dart';
import 'package:cargo/data/local/user_dao.dart';
import 'package:cargo/models/cargo_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late CargoDao dao;
  late int batCargo;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await openAppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    dao = CargoDao(db);
    final users = UserDao(db);
    final bat = await users.register(
      name: 'Бат',
      phone: '99112233',
      password: 'secret1',
    );
    final saraa = await users.register(
      name: 'Сараа',
      phone: '88445566',
      password: 'secret1',
    );
    batCargo = await dao.add(
      userId: bat.id,
      trackCode: 'AAAA11111',
      description: 'Гутал',
    );
    await dao.add(
      userId: saraa.id,
      trackCode: 'BBBB22222',
      description: 'Цүнх',
    );
  });

  tearDown(() => db.close());

  test('трак код, утсаар хайна', () async {
    expect((await dao.search(query: 'aaaa')).single.ownerName, 'Бат');
    expect((await dao.search(query: '8844')).single.ownerName, 'Сараа');
    expect(await dao.search(), hasLength(2));
  });

  test('төлвөөр шүүж, тоолно', () async {
    await dao.advance(batCargo);
    final found = await dao.search(status: CargoStatus.arrivedWarehouse);
    expect(found.single.id, batCargo);
    expect(await dao.countByStatus(), {
      CargoStatus.registered: 1,
      CargoStatus.arrivedWarehouse: 1,
    });
  });

  test('жин зөвхөн агуулахад, үнэ автоматаар', () async {
    await expectLater(
      dao.setWeight(batCargo, 2.5),
      throwsA(isA<CargoRuleException>()),
    );
    await dao.advance(batCargo);
    await dao.setWeight(batCargo, 2.5);
    expect((await dao.findById(batCargo))?.price, calculatePrice(2.5));
  });

  test('жингүй бол төлөв, түүх өөрчлөгдөхгүй', () async {
    await dao.advance(batCargo);
    await expectLater(
      dao.advance(batCargo),
      throwsA(isA<CargoRuleException>()),
    );
    final cargo = await dao.findById(batCargo);
    expect(cargo?.status, CargoStatus.arrivedWarehouse);
    expect(await dao.historyOf(batCargo), hasLength(2));
  });

  test('бүтэн зам: 5 төлөв, 5 түүх', () async {
    await dao.advance(batCargo);
    await dao.setWeight(batCargo, 2.5);
    await dao.advance(batCargo);
    await dao.advance(batCargo);
    await dao.advance(batCargo);
    expect((await dao.findById(batCargo))?.status, CargoStatus.delivered);
    expect(await dao.historyOf(batCargo), hasLength(5));
  });
}
