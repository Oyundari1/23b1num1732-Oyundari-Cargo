# Карго

Гадаадаас ирж буй ачааг бүртгэж, явцыг нь хянах Flutter апп.
Хэрэглэгч ачаагаа бүртгүүлж хянана. Админ ачааг жинлэж, төлөвийг нь урагшлуулна.

## Оюутан ба тариф

| | |
|---|---|
| Оюутны код | 23b1num1732 |
| Сүүлийн цифр | 2 |
| 1 кг-ийн тариф | 2500 + 100 × 2 = **2700₮** |
| Доод үнэ | 3000₮ |

Жишээ: 2.5 кг × 2700₮ = 6750₮.

## Админы туршилтын бүртгэл

| Утас | Нууц үг |
|---|---|
| 99000000 | admin123 |

Өгөгдлийн сан анх үүсэхэд бүртгэл бэлэн байна. Аппаас бүртгүүлсэн хүн үргэлж "Хэрэглэгч" байна.

## Ажиллуулах заавар

Шаардлага: Flutter (Dart 3), Android emulator эсвэл утас.

```bash
git clone https://github.com/Oyundari1/23b1num1732-Oyundari-Cargo.git
cd 23b1num1732-Oyundari-Cargo
flutter pub get
flutter run
```

Шалгах, тест ажиллуулах:

```bash
flutter analyze
flutter test
```

Интернэтгүй үед апп SQLite-ээр ажиллана.

## Дэлгэцийн зураг

| Нэвтрэх | Миний ачаа | Дэлгэрэнгүй |
|---|---|---|
| ![Нэвтрэх](/screenshots/login.png) | ![Миний ачаа](/screenshots/customer_list.png) | ![Дэлгэрэнгүй](/screenshots/cargo_detail.png) |

| Админы жагсаалт | Жин ба төлөв |
|---|---|
| ![Админы жагсаалт](/screenshots/admin_list.png) | ![Жин ба төлөв](/screenshots/admin_cargo.png) |

## Хавтасны бүтэц

```
lib/
  main.dart        SQLite, Firebase-ийг эхлүүлнэ
  app.dart         хамаарлуудыг угсарна (DI), theme, router
  core/            router, theme, validator, үнэ ба төлөвийн дүрэм
  models/          AppUser, Cargo, CargoStatus (цэвэр Dart)
  data/local/      SQLite: хүснэгт, UserDao, CargoDao, нэвтрэлтийн хадгалалт
  data/firebase/   CloudRepository: Firebase Auth, Firestore
  providers/       AuthProvider, CargoProvider, AdminCargoProvider
  screens/         дэлгэцүүд
  widgets/         дундын виджетүүд
test/              unit ба widget тест
firestore.rules    Security Rules
```

Давхаргын чиглэл: `screens -> providers -> data -> SQLite / Firebase`. Дэлгэцэд SQL байхгүй.

## Өгөгдөл хадгалалт

**SQLite (үндсэн сан)**

| Хүснэгт | Үүрэг |
|---|---|
| users | Хэрэглэгч. Утас давхардахгүй, нууц үг hash + salt хэлбэрээр |
| cargos | Ачаа. `user_id` → users, трак код давхардахгүй |
| status_history | Төлөвийн түүх. `cargo_id` → cargos, ачаа устахад хамт устна |

Төлөв солих, түүх бичих үйлдлийг нэг transaction-д хийнэ. Бүх query параметртэй (`?`).

**Firebase (үүлэн хуулбар)**

- Firebase Auth: утсыг `99112233@cargo.app` хэлбэртэй болгож нэвтэрнэ.
- Firestore: `users/{uid}`, `cargos/{трак код}`.
- Security Rules: аппаас зөвхөн `customer` роль үүсгэнэ, ролийг аппаас өөрчлөх боломжгүй. Хэрэглэгч зөвхөн өөрийн ачааг уншина. Жин, төлөвийг зөвхөн админ, дүрмийн дагуу өөрчилнө.

## Ашигласан сангууд

| Сан | Шалтгаан |
|---|---|
| provider | Төлөв удирдлага  |
| go_router | Навигаци, ролийн хамгаалалт  |
| sqflite | SQLite  |
| firebase_core, firebase_auth, cloud_firestore | Firebase |
| path | Өгөгдлийн сангийн файлын зам угсрах |
| crypto | Нууц үгийг hash хийх |
| flutter_secure_storage | Нэвтэрсэн хэрэглэгчийн id-г шифрлэж хадгалах |
| sqflite_common_ffi (dev) | Тестэд санах ойн SQLite ашиглах |
| mocktail (dev) | Тестэд хуурамч UserDao үүсгэх |

## Тест

24 unit тест, 1 widget тест: үнэ, төлөвийн дүрэм, validator, эрхийн шалгалт, SQLite, хайлт, нэвтрэх форм.

## Хийж амжаагүй зүйл

- Өгөгдөл Firestore руу хуулагддаг боловч аппад буцааж уншихгүй. Тиймээс хоёр өөр утасны өгөгдөл хоорондоо синхрончлогдохгүй.
- Нууц үг сэргээх, солих боломжгүй.
- Төлөв өөрчлөгдөхөд push мэдэгдэл илгээхгүй.

## Ашигласан эх сурвалж

- Хичээлийн лекц 3, 4, 6, 7, 8, 9 ба Лаб 5: go_router, Provider, форм, SQLite / DAO, Firebase, архитектур, тест.
