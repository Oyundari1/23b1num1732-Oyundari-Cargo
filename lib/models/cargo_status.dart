enum CargoStatus {
  registered('Бүртгүүлсэн'),
  arrivedWarehouse('Агуулахад ирсэн'),
  inTransit('Тээвэрлэж байна'),
  arrivedUb('УБ-д ирсэн'),
  delivered('Олгосон');

  const CargoStatus(this.label);
  final String label;

  // Дараагийн шат. Сүүлийн шат бол null
  CargoStatus? get next => switch (this) {
    CargoStatus.registered => CargoStatus.arrivedWarehouse,
    CargoStatus.arrivedWarehouse => CargoStatus.inTransit,
    CargoStatus.inTransit => CargoStatus.arrivedUb,
    CargoStatus.arrivedUb => CargoStatus.delivered,
    CargoStatus.delivered => null,
  };

  // Хэрэглэгч зөвхөн энэ төлөвт засаж, устгана
  bool get canEdit => this == CargoStatus.registered;

  // Админ зөвхөн энэ төлөвт жин бүртгэнэ
  bool get canSetWeight => this == CargoStatus.arrivedWarehouse;
}
