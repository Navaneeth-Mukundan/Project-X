import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/realtime/socket_service.dart';
import '../../../shared/models/home.dart';
import '../../../shared/stores/watchlist_store.dart';
import '../data/watchlist_repository.dart';

/// Live numbers for the stocks in the local watchlist. Home and the Watchlist
/// screen each own one. Cached copies show first, then fresh ones replace
/// them; a stock that cannot be loaded is marked [failed], never dropped.
class WatchlistFeed extends ChangeNotifier {
  WatchlistFeed(this._repo, this._store, {SocketService? socket}) : _socket = socket {
    _store.addListener(_onStore);
    _sub = socket?.quotes.listen(_onTick);
  }

  final SocketService? _socket;
  StreamSubscription<QuoteUpdate>? _sub;
  final Set<String> _joined = {};

  final WatchlistRepository _repo;
  final WatchlistStore _store;

  final Map<String, WatchQuote> quotes = {};
  final Set<String> failed = {};
  final Set<String> _pending = {};
  bool _disposed = false;

  List<String> get symbols => _store.symbols;

  /// Some starred stock has no numbers yet and has not failed: show skeleton rows.
  bool get loading => symbols.any((s) => !quotes.containsKey(s) && !failed.contains(s));

  /// Every starred stock failed and nothing is cached: show the error state.
  bool get allFailed => symbols.isNotEmpty && symbols.every((s) => failed.contains(s) && !quotes.containsKey(s));

  /// When the oldest stale quote was fetched, or null if all are fresh.
  DateTime? get staleSince {
    DateTime? oldest;
    for (final s in symbols) {
      final q = quotes[s];
      if (q != null && q.stale && (oldest == null || q.fetchedAt.isBefore(oldest))) oldest = q.fetchedAt;
    }
    return oldest;
  }

  /// Quotes in watchlist order (stocks without numbers are skipped).
  List<WatchQuote> get ordered => [
        for (final s in symbols)
          if (quotes[s] != null) quotes[s]!,
      ];

  /// Biggest move first (up or down), at most [max].
  List<WatchItem> biggestMoves({int max = 5}) {
    final items = [for (final q in ordered) q.item]
      ..sort((a, b) => (b.changePct.value ?? 0).abs().compareTo((a.changePct.value ?? 0).abs()));
    return items.take(max).toList();
  }

  /// Red flags (watch / bad) across the whole watchlist, in watchlist order.
  List<FlaggedStock> get flagged => [
        for (final q in ordered)
          for (final f in q.flags) FlaggedStock(symbol: q.item.symbol, name: q.item.name, flag: f),
      ];

  Future<void> start() => _load(symbols);

  /// Pull to refresh / Try again: asks for fresh numbers for every stock.
  Future<void> refresh() {
    failed.clear();
    return _load(symbols, force: true);
  }

  /// Joins a room for each starred stock that has numbers, leaves the rest.
  void _syncRooms() {
    final socket = _socket;
    if (socket == null) return;
    for (final s in [..._joined]) {
      if (!_store.contains(s)) {
        socket.leave(s);
        _joined.remove(s);
      }
    }
    for (final s in symbols) {
      final q = quotes[s];
      if (q != null && _joined.add(s)) socket.join(s, lastPrice: q.item.price.value);
    }
  }

  void _onTick(QuoteUpdate u) {
    final q = quotes[u.symbol];
    if (_disposed || q == null || !_store.contains(u.symbol)) return;
    quotes[u.symbol] = WatchQuote(
      item: q.item.copyWith(price: u.quote.price, changePct: u.quote.changePct),
      flags: q.flags,
      fetchedAt: q.fetchedAt,
      stale: q.stale,
    );
    notifyListeners();
  }

  void _onStore() {
    quotes.removeWhere((s, _) => !_store.contains(s));
    failed.removeWhere((s) => !_store.contains(s));
    final fresh = [for (final s in symbols) if (!quotes.containsKey(s) && !_pending.contains(s)) s];
    _syncRooms();
    notifyListeners();
    if (fresh.isNotEmpty) _load(fresh);
  }

  Future<void> _load(List<String> list, {bool force = false}) async {
    final todo = [for (final s in list) if (force || !_pending.contains(s)) s];
    if (todo.isEmpty) return;
    _pending.addAll(todo);
    if (!force) {
      // Cache first: rows fill in instantly while the network call runs.
      await Future.wait([
        for (final s in todo)
          _repo.cached(s).then((q) {
            if (q != null && !_disposed && _store.contains(s) && !quotes.containsKey(s)) quotes[s] = q;
          }).catchError((_) {}),
      ]);
      if (_disposed) return;
      _syncRooms();
      notifyListeners();
    }
    await Future.wait([
      for (final s in todo)
        _repo.fresh(s).then((q) {
          if (_disposed || !_store.contains(s)) return;
          quotes[s] = q;
          failed.remove(s);
        }).catchError((_) {
          if (_disposed || !_store.contains(s)) return;
          if (!quotes.containsKey(s)) failed.add(s);
        }),
    ]);
    _pending.removeAll(todo);
    if (!_disposed) {
      _syncRooms();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    for (final s in _joined) {
      _socket?.leave(s);
    }
    _store.removeListener(_onStore);
    super.dispose();
  }
}
