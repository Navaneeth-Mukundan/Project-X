import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/cache/cached_fetcher.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_error.dart';
import '../../../shared/models/search.dart';
import '../../home/data/home_repository.dart';
import '../data/search_repository.dart';

enum SearchPhase { idle, loading, results, empty, error }

/// Search state for one open Search screen: 250 ms debounce, min 2 characters,
/// and results from an older query never overwrite a newer one.
/// (Named StockSearchController to avoid Flutter's own SearchController.)
class StockSearchController extends ChangeNotifier {
  StockSearchController(this._search, this._home);

  final SearchRepository _search;
  final HomeRepository _home;

  static const debounce = Duration(milliseconds: 250);
  static const minChars = 2;

  String query = '';
  SearchPhase phase = SearchPhase.idle;
  List<SearchResult> results = const [];
  List<SearchResult> mostSearched = const [];
  bool stale = false;
  DateTime? fetchedAt;
  Object? error;

  Timer? _timer;
  int _token = 0;
  ApiCancelToken? _inFlight;
  bool _disposed = false;

  /// "Most searched today" shown before typing. Comes with /home; silent if
  /// unavailable (the section just hides).
  Future<void> loadMostSearched() async {
    final cached = await _home.cachedHome();
    if (_disposed) return;
    if (cached != null) {
      mostSearched = cached.data.mostSearched;
      notifyListeners();
    }
    try {
      final fresh = await _home.home();
      if (_disposed) return;
      mostSearched = fresh.data.mostSearched;
      notifyListeners();
    } catch (_) {}
  }

  void onQueryChanged(String q) {
    query = q;
    _timer?.cancel();
    if (q.trim().length < minChars) {
      _token++; // drop anything in flight
      _inFlight?.cancel('query cleared');
      phase = SearchPhase.idle;
      results = const [];
      stale = false;
      notifyListeners();
      return;
    }
    _timer = Timer(debounce, () => _run(q));
  }

  Future<void> retry() => _run(query);

  Future<void> _run(String q) async {
    final token = ++_token;
    _inFlight?.cancel('newer query'); // the older request no longer matters
    final cancel = _inFlight = ApiCancelToken();
    phase = SearchPhase.loading;
    error = null;
    notifyListeners();
    try {
      final Fetched<List<SearchResult>> r = await _search.search(q, cancelToken: cancel);
      if (_disposed || token != _token) return;
      results = r.data;
      stale = r.stale;
      fetchedAt = r.fetchedAt;
      phase = r.data.isEmpty ? SearchPhase.empty : SearchPhase.results;
    } catch (e) {
      if (_disposed || token != _token) return;
      error = AppException.from(e);
      phase = SearchPhase.error;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _inFlight?.cancel('closed');
    super.dispose();
  }
}
