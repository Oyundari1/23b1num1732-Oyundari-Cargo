import '../models/cargo_status.dart';

const studentLastDigit = 2;

// 1 кг-ийн тариф, төгрөгөөр
const tariffPerKg = 2500 + 100 * studentLastDigit;

const minPrice = 3000;
const maxWeightKg = 1000;

// Дүрэм зөрчсөн үед шидэх алдаа
class CargoRuleException implements Exception {
  const CargoRuleException(this.message);
  final String message;

  @override
  String toString() => message;
}

int calculatePrice(double weightKg, {int tariff = tariffPerKg}) {
  final price = (weightKg * tariff).round();
  return price < minPrice ? minPrice : price;
}

// Дараагийн төлөвийг буцаана
CargoStatus advanceStatus(CargoStatus current, {required double? weightKg}) {
  final next = current.next;
  if (next == null) {
    throw const CargoRuleException('Ачаа аль хэдийн олгогдсон');
  }
  if (next == CargoStatus.inTransit && weightKg == null) {
    throw const CargoRuleException('Эхлээд жинг бүртгэнэ үү');
  }
  return next;
}
