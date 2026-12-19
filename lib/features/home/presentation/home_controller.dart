import 'package:flutter/foundation.dart';
import '../../../core/cache/cached_fetcher.dart';
import '../../../core/network/api_error.dart';
import '../../../shared/models/home.dart';
import '../data/home_repository.dart';

/// Cache first, then refresh; a failed refresh keeps the cached copy (stale).
class HomeController extends ChangeNotifier {
  HomeController(this._repo);
  final HomeRepository _repo;

  Fetched<HomeData>? data;
  Object? error;
  bool _disposed = false;

  bool get isLoading => data == null && error == null;

  Future<void> load() async {
    final cached = await _repo.cachedHome();
    if (_disposed) return;
    if (cached != null) {
      data = cached;
      notifyListeners();
    }
    await refresh();
  }

  Future<void> refresh() async {
    try {
      final fresh = await _repo.home();
      if (_disposed) return;
      data = fresh;
      error = null;
    } catch (e) {
      if (_disposed) return;
      if (data == null) error = e is AppException ? e : const AppException(AppError.unknown);
    }
    notifyListeners();
  }

  Future<void> retry() {
    data = null;
    error = null;
    notifyListeners();
    return load();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
