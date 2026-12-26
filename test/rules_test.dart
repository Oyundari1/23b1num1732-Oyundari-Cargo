import 'package:cargo/core/cargo_rules.dart';
import 'package:cargo/core/validators.dart';
import 'package:cargo/models/cargo_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('үнэ: даалгаврын 3 жишээ', () {
    expect(calculatePrice(2.5, tariff: 2500), 6250);
    expect(calculatePrice(1.234, tariff: 2500), 3085);
    expect(calculatePrice(0.5, tariff: 2500), 3000);
  });

  test('төлөв нэг алхам урагшилна', () {
    expect(
      advanceStatus(CargoStatus.registered, weightKg: null),
      CargoStatus.arrivedWarehouse,
    );
  });

  test('жингүй ачааг тээвэрлэж болохгүй', () {
    expect(
      () => advanceStatus(CargoStatus.arrivedWarehouse, weightKg: null),
      throwsA(isA<CargoRuleException>()),
    );
  });

  test('олгосон ачаа цааш явахгүй', () {
    expect(
      () => advanceStatus(CargoStatus.delivered, weightKg: 2),
      throwsA(isA<CargoRuleException>()),
    );
  });

  test('утасны дүрэм', () {
    expect(validatePhone('99112233'), isNull);
    expect(validatePhone('9911223'), isNotNull);
    expect(validatePhone('12345678'), isNotNull);
  });

  test('трак кодын дүрэм', () {
    expect(validateTrackCode('abcd1234'), isNull);
    expect(validateTrackCode('ABC123'), isNotNull);
    expect(validateTrackCode('АЧАА12345'), isNotNull);
    expect(normalizeTrackCode(' abcd1234 '), 'ABCD1234');
  });

  test('жингийн хязгаар', () {
    expect(validateWeight('0'), isNotNull);
    expect(validateWeight('1000'), isNull);
    expect(validateWeight('1000.1'), isNotNull);
  });
}
