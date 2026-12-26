import 'cargo_rules.dart';

String? validateName(String? value) {
  final v = value?.trim() ?? '';
  return v.isEmpty ? 'Нэрээ оруулна уу' : null;
}

String? validatePhone(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Утасны дугаараа оруулна уу';
  if (!RegExp(r'^[6-9]\d{7}$').hasMatch(v)) {
    return 'Утас 8 оронтой, 6–9-өөр эхэлнэ';
  }
  return null;
}

String? validatePassword(String? value) {
  final v = value ?? '';
  if (v.isEmpty) return 'Нууц үгээ оруулна уу';
  if (v.length < 6) return 'Нууц үг хамгийн багадаа 6 тэмдэгт';
  return null;
}

String normalizeTrackCode(String value) => value.trim().toUpperCase();

String? validateTrackCode(String? value) {
  final v = normalizeTrackCode(value ?? '');
  if (v.isEmpty) return 'Трак код оруулна уу';
  if (!RegExp(r'^[A-Z0-9]{8,20}$').hasMatch(v)) {
    return 'Трак код 8–20 латин үсэг, тоо байна';
  }
  return null;
}

String? validateDescription(String? value) {
  final v = value?.trim() ?? '';
  return v.isEmpty ? 'Барааны тайлбар оруулна уу' : null;
}

String? validateWeight(String? value) {
  final v = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
  if (v == null) return 'Жинг тоогоор оруулна уу';
  if (!(v > 0 && v <= maxWeightKg)) {
    return 'Жин 0-ээс их, $maxWeightKg кг хүртэл байна';
  }
  return null;
}
