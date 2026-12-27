import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/cargo_rules.dart';
import '../data/firebase/cloud_repository.dart';
import '../data/local/session_storage.dart';
import '../data/local/user_dao.dart';
import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._users, this._storage, [this._cloud]);

  final UserDao _users;
  final SessionStorage _storage;
  final CloudRepository? _cloud; // тестэд, Firebase-гүй үед null

  AppUser? _user;
  bool _isRestoring = true;
  bool _isLoading = false;

  AppUser? get user => _user;
  bool get isRestoring => _isRestoring;
  bool get isLoading => _isLoading;

  // Апп нээгдэхэд өмнөх нэвтрэлтийг сэргээнэ
  Future<void> restore() async {
    try {
      final id = int.tryParse(await _storage.read() ?? '');
      if (id != null) _user = await _users.findById(id);
    } catch (e) {
      debugPrint('Нэвтрэлт сэргээж чадсангүй: $e');
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  // Амжилттай бол null, үгүй бол алдааны мессеж
  Future<String?> login(String phone, String password) =>
      _run(password, () async {
        final user = await _users.login(phone, password);
        if (user == null) {
          throw const CargoRuleException('Утас эсвэл нууц үг буруу');
        }
        return user;
      });

  Future<String?> register({
    required String name,
    required String phone,
    required String password,
  }) => _run(
    password,
    () => _users.register(name: name, phone: phone, password: password),
  );

  Future<void> logout() async {
    await _storage.clear();
    unawaited(_cloud?.signOut());
    _user = null;
    notifyListeners();
  }

  Future<String?> _run(
    String password,
    Future<AppUser> Function() action,
  ) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await action();
      await _storage.write('${user.id}');
      _user = user;

      unawaited(_cloud?.signIn(user, password));
      return null;
    } on CargoRuleException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('Нэвтрэлтийн алдаа: $e');
      return 'Алдаа гарлаа. Дахин оролдоно уу';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
