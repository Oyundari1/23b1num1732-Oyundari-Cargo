import 'package:cargo/core/router.dart';
import 'package:cargo/data/local/session_storage.dart';
import 'package:cargo/data/local/user_dao.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/providers/auth_provider.dart';
import 'package:cargo/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class MockUserDao extends Mock implements UserDao {}

const customer = AppUser(
  id: 2,
  name: 'Бат',
  phone: '99112233',
  role: UserRole.customer,
);
const admin = AppUser(
  id: 1,
  name: 'Админ',
  phone: '99000000',
  role: UserRole.admin,
);

String? go(AppUser? user, String path) =>
    redirectFor(isRestoring: false, user: user, path: path);

void main() {
  test('хэрэглэгч админы зам руу орж чадахгүй', () {
    expect(go(customer, '/admin'), '/home');
    expect(go(customer, '/admin/cargo/1'), '/home');
    expect(go(customer, '/home'), isNull);
  });

  test('админ ба нэвтрээгүй хүн', () {
    expect(go(admin, '/admin'), isNull);
    expect(go(admin, '/home'), '/admin');
    expect(go(null, '/home'), '/login');
  });

  test('restore: хадгалсан id-аар нэвтэрсэн хэвээр', () async {
    final dao = MockUserDao();
    when(() => dao.findById(2)).thenAnswer((_) async => customer);
    final auth = AuthProvider(dao, MemorySessionStorage('2'));
    await auth.restore();
    expect(auth.user?.name, 'Бат');
    expect(auth.isRestoring, isFalse);
  });

  testWidgets('буруу нууц үгэнд мессеж гарна', (tester) async {
    final dao = MockUserDao();
    when(() => dao.login('99112233', 'wrong123')).thenAnswer((_) async => null);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(dao, MemorySessionStorage()),
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    // Хоосон форм: validator зогсооно
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    expect(find.text('Утасны дугаараа оруулна уу'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-phone')), '99112233');
    await tester.enterText(find.byKey(const Key('login-password')), 'wrong123');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Утас эсвэл нууц үг буруу'), findsOneWidget);
  });
}
