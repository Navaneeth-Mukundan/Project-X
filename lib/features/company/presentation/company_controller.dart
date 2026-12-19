import 'package:flutter/foundation.dart';
import '../../../core/cache/cached_fetcher.dart';
import '../../../core/network/api_error.dart';
import '../../../shared/models/chart.dart';
import '../../../shared/models/company.dart';
import '../data/company_repository.dart';

/// State for one Company screen. Cache first (instant), then refresh. If the
/// refresh fails the cached copy stays on screen, flagged stale. Only a cold
/// failure, or a company that no longer exists, becomes an error.
class CompanyController extends ChangeNotifier {
  CompanyController(this._repo, this.symbol, {this.onLoaded});

  final CompanyRepository _repo;
  final String symbol;

  /// Called each time company data arrives (used for "recently viewed").
  final void Function(Company company)? onLoaded;

  Fetched<Company>? data;
  Object? error;
  bool _disposed = false;

  bool get isLoading => data == null && error == null;
  bool get isNotFound => error is AppException && (error as AppException).error == AppError.notFound;

  Future<void> load() async {
    final cached = await _repo.cachedCompany(symbol);
    if (_disposed) return;
    if (cached != null) {
      data = cached;
      notifyListeners();
    }
    await refresh();
  }

  /// Also used by pull-to-refresh, which awaits it.
  Future<void> refresh() async {
    try {
      final fresh = await _repo.company(symbol);
      if (_disposed) return;
      data = fresh;
      error = null;
      onLoaded?.call(fresh.data);
    } on AppException catch (e) {
      if (_disposed) return;
      // Keep what we have; only a vanished company replaces it.
      if (e.error == AppError.notFound || data == null) {
        data = null;
        error = e;
      }
    } catch (_) {
      if (_disposed) return;
      if (data == null) error = const AppException(AppError.unknown);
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

/// Chart card state: selected range + its data. A failure here never touches
/// the rest of the screen.
class ChartController extends ChangeNotifier {
  ChartController(this._repo, this.symbol);

  final CompanyRepository _repo;
  final String symbol;

  ChartRange range = ChartRange.y1;
  Fetched<ChartData>? data;
  Object? error;
  bool isLoading = true;
  bool _disposed = false;
  int _token = 0; // drops results from a range the user already left

  Future<void> load() => _load(range);

  Future<void> select(ChartRange r) {
    if (r == range && (data != null || isLoading)) return Future.value();
    range = r;
    return _load(r);
  }

  Future<void> retry() => _load(range);

  Future<void> _load(ChartRange r) async {
    final token = ++_token;
    data = null;
    error = null;
    isLoading = true;
    notifyListeners();

    final cached = await _repo.cachedChart(symbol, r);
    if (_disposed || token != _token) return;
    if (cached != null) {
      data = cached;
      notifyListeners();
    }
    try {
      final fresh = await _repo.chart(symbol, r);
      if (_disposed || token != _token) return;
      data = fresh;
      error = null;
    } catch (e) {
      if (_disposed || token != _token) return;
      if (data == null) error = e;
    }
    isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
