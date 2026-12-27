import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/cargo_rules.dart';
import '../data/firebase/cloud_repository.dart';
import '../data/local/cargo_dao.dart';
import '../models/app_user.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';
import 'cargo_provider.dart' show CargoDetail;

class AdminCargoProvider extends ChangeNotifier {
  AdminCargoProvider(this._dao, [this._cloud]);
  final CargoDao _dao;
  final CloudRepository? _cloud;

  bool _isActive = false;
  List<Cargo> _items = [];
  Map<CargoStatus, int> _counts = {};
  CargoStatus? _status;
  String _query = '';
  bool _isLoading = false;
  String? _error;
  Timer? _debounce;
  int _requestId = 0;

  List<Cargo> get items => List.unmodifiable(_items);
  CargoStatus? get status => _status;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int countOf(CargoStatus status) => _counts[status] ?? 0;
  int get totalCount => _counts.values.fold<int>(0, (sum, n) => sum + n);

  // Зөвхөн админ нэвтэрсэн үед ачаална
  void bind(AppUser? user) {
    final isActive = user?.isAdmin ?? false;
    if (isActive == _isActive) return;
    _isActive = isActive;
    _debounce?.cancel();
    _requestId++;
    _items = [];
    _counts = {};
    _status = null;
    _query = '';
    _error = null;
    _isLoading = false;
    if (isActive) {
      load();
    } else {
      notifyListeners();
    }
  }

  void setStatus(CargoStatus? status) {
    _status = status;
    load();
  }

  // Бичиж дуустал 400 мс хүлээгээд нэг л удаа хайна
  void setQuery(String query) {
    _query = query;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), load);
  }

  Future<void> load() async {
    if (!_isActive) return;
    final id = ++_requestId;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final items = await _dao.search(query: _query, status: _status);
      final counts = await _dao.countByStatus();
      if (id == _requestId) {
        _items = items;
        _counts = counts;
      }
    } catch (e) {
      debugPrint('Админы жагсаалтын алдаа: $e');
      if (id == _requestId) _error = 'Ачааг уншиж чадсангүй';
    } finally {
      if (id == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<CargoDetail> detail(int id) async {
    final cargo = await _dao.findById(id);
    if (cargo == null) throw const CargoRuleException('Ачаа олдсонгүй');
    return (cargo: cargo, history: await _dao.historyOf(id));
  }

  // Амжилттай бол null, үгүй бол алдааны мессеж

  Future<String?> setWeight(int id, double weightKg) => _change(() async {
    await _dao.setWeight(id, weightKg);
    final cargo = await _dao.findById(id);
    if (cargo != null) unawaited(_cloud?.saveWeight(cargo));
  });

  Future<String?> advance(int id) => _change(() async {
    await _dao.advance(id);
    final cargo = await _dao.findById(id);
    if (cargo != null) unawaited(_cloud?.saveStatus(cargo));
  });

  Future<String?> _change(Future<void> Function() action) async {
    if (!_isActive) return 'Зөвхөн админ хийх боломжтой';
    try {
      await action();
      await load();
      return null;
    } on CargoRuleException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('Админы үйлдлийн алдаа: $e');
      return 'Алдаа гарлаа. Дахин оролдоно уу';
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
