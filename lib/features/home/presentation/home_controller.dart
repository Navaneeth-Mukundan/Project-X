import 'package:flutter/foundation.dart';
import '../../../core/cache/cached_fetcher.dart';
import '../../../core/network/api_error.dart';
import '../../../shared/models/home.dart';
import '../../watchlist/presentation/watchlist_feed.dart';
import '../data/home_repository.dart';

/// Cache first, then refresh; a failed refresh keeps the cached copy (stale).
/// Indices and Most searched come from /home. "Your stocks today" and the red
/// flags card come from the local watchlist, through [feed].
class HomeController extends ChangeNotifier {
  HomeController(this._repo, this.feed) {
    feed.addListener(notifyListeners);
  }
  final HomeRepository _repo;
  final WatchlistFeed feed;

  Fetched<HomeData>? data;
  Object? error;
  bool _disposed = false;

  bool get isLoading => data == null && error == null;

  Future<void> load() async {
    feed.start();
    final cached = await _repo.cachedHome();
    if (_disposed) return;
    if (cached != null) {
      data = cached;
      notifyListeners();
    }
    await _fetchHome();
  }

  /// Pull to refresh: the home call and the watchlist numbers together.
  Future<void> refresh() async {
    final watch = feed.refresh();
    await _fetchHome();
    await watch;
  }

  Future<void> _fetchHome() async {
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
    feed.removeListener(notifyListeners);
    feed.dispose();
    super.dispose();
  }
}
