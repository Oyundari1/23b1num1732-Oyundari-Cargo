import 'cargo_status.dart';

class Cargo {
  const Cargo({
    required this.id,
    required this.userId,
    required this.trackCode,
    required this.description,
    required this.status,
    required this.createdAt,
    this.weightKg,
    this.price,
    this.ownerName,
    this.ownerPhone,
  });

  final int id;
  final int userId;
  final String trackCode;
  final String description;
  final CargoStatus status;
  final DateTime createdAt;
  final double? weightKg; // жинлэх хүртэл null
  final int? price;
  final String? ownerName;
  final String? ownerPhone;

  factory Cargo.fromMap(Map<String, Object?> map) => Cargo(
    id: map['id'] as int,
    userId: map['user_id'] as int,
    trackCode: map['track_code'] as String,
    description: map['description'] as String,
    status: CargoStatus.values.byName(map['status'] as String),
    createdAt: DateTime.parse(map['created_at'] as String),
    weightKg: (map['weight_kg'] as num?)?.toDouble(),
    price: map['price'] as int?,
    ownerName: map['owner_name'] as String?,
    ownerPhone: map['owner_phone'] as String?,
  );
}

class StatusEvent {
  const StatusEvent({required this.status, required this.createdAt});

  final CargoStatus status;
  final DateTime createdAt;

  factory StatusEvent.fromMap(Map<String, Object?> map) => StatusEvent(
    status: CargoStatus.values.byName(map['status'] as String),
    createdAt: DateTime.parse(map['created_at'] as String),
  );
}
