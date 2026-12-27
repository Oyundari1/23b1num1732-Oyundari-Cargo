import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/cargo_rules.dart';
import '../data/firebase/cloud_repository.dart';
import '../data/local/cargo_dao.dart';
import '../models/app_user.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';

typedef CargoDetail = ({Cargo cargo, List<StatusEvent> history});

// Нэвтэрсэн хэрэглэгчийн өөрийн ачаа
class CargoProvider extends ChangeNotifier {
  CargoProvider(this._dao, [this._cloud]);
  final CargoDao _dao;
  final CloudRepository? _cloud;

  int? _userId;
  List<Cargo> _items = [];
  bool _isLoading = false;
  String? _error;

  List<Cargo> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Олгогдоогүй ачаануудын нийт төлбөр
  int get totalDue => _items
      .where((c) => c.status != CargoStatus.delivered)
      .fold<int>(0, (sum, c) => sum + (c.price ?? 0));

  Cargo? byId(int id) => _items.where((c) => c.id == id).firstOrNull;

  // Хэрэглэгч солигдоход хуучин хүний өгөгдлийг цэвэрлэнэ
  void bind(AppUser? user) {
    final id = (user == null || user.isAdmin) ? null : user.id;
    if (id == _userId) return;
    _userId = id;
    _items = [];
    _error = null;
    _isLoading = false;
    if (id == null) {
      notifyListeners();
    } else {
      load();
    }
  }

  Future<void> load() async {
    final id = _userId;
    if (id == null) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final items = await _dao.forUser(id);
      if (id == _userId) _items = items;
    } catch (e) {
      debugPrint('Ачаалах алдаа: $e');
      if (id == _userId) _error = 'Ачааг уншиж чадсангүй';
    } finally {
      if (id == _userId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<CargoDetail> detail(int id) async {
    final cargo = await _dao.findById(id);
    if (cargo == null || cargo.userId != _userId) {
      throw const CargoRuleException('Ачаа олдсонгүй');
    }
    return (cargo: cargo, history: await _dao.historyOf(id));
  }

  // Амжилттай бол null, үгүй бол алдааны мессеж

  Future<String?> add(String trackCode, String description) =>
      _change((userId) async {
        final id = await _dao.add(
          userId: userId,
          trackCode: trackCode,
          description: description,
        );
        final cargo = await _dao.findById(id);
        if (cargo != null) unawaited(_cloud?.createCargo(cargo));
      });

  Future<String?> update(int id, String trackCode, String description) =>
      _change((userId) async {
        final before = await _dao.findById(id);
        await _dao.update(
          id: id,
          userId: userId,
          trackCode: trackCode,
          description: description,
        );
        final after = await _dao.findById(id);
        if (before != null && after != null) {
          unawaited(_cloud?.updateCargo(before, after));
        }
      });

  Future<String?> delete(int id) => _change((userId) async {
    final cargo = await _dao.findById(id);
    await _dao.delete(id: id, userId: userId);
    if (cargo != null) unawaited(_cloud?.deleteCargo(cargo));
  });

  Future<String?> _change(Future<void> Function(int userId) action) async {
    final userId = _userId;
    if (userId == null) return 'Дахин нэвтэрнэ үү';
    try {
      await action(userId);
      await load();
      return null;
    } on CargoRuleException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('Хадгалах алдаа: $e');
      return 'Алдаа гарлаа. Дахин оролдоно уу';
    }
  }
}
