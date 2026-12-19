import 'package:flutter/foundation.dart';
import '../../../shared/stores/watchlist_store.dart';
import 'watchlist_feed.dart';

enum WatchSort { mine, move, name }

/// State for the Watchlist tab: which sort is on, and remove / undo / reorder.
/// The list itself and its numbers come from the shared [WatchlistStore] and
/// this screen's [WatchlistFeed].
class WatchlistController extends ChangeNotifier {
  WatchlistController(this.feed, this._store) {
    feed.addListener(notifyListeners);
  }

  final WatchlistFeed feed;
  final WatchlistStore _store;

  WatchSort sort = WatchSort.mine;

  /// Drag handles only make sense in the user's own order.
  bool get canReorder => sort == WatchSort.mine;

  void start() => feed.start();

  void setSort(WatchSort s) {
    if (s == sort) return;
    sort = s;
    notifyListeners();
  }

  /// Symbols in the order the list shows them.
  List<String> get symbols {
    final list = [..._store.symbols];
    switch (sort) {
      case WatchSort.mine:
        break;
      case WatchSort.move:
        // Biggest move first, up or down. Stocks with no numbers go last.
        double move(String s) => feed.quotes[s]?.item.changePct.value?.abs() ?? -1;
        list.sort((a, b) {
          final c = move(b).compareTo(move(a));
          return c != 0 ? c : a.compareTo(b);
        });
      case WatchSort.name:
        list.sort();
    }
    return list;
  }

  /// [newIndex] follows Flutter's ReorderableListView convention.
  void reorder(int oldIndex, int newIndex) {
    if (!canReorder) return;
    if (newIndex > oldIndex) newIndex -= 1;
    if (newIndex == oldIndex) return;
    _store.move(oldIndex, newIndex);
  }

  /// Returns where the stock was so the caller can offer Undo.
  int? remove(String symbol) => _store.remove(symbol);
  void undoRemove(String symbol, int index) => _store.insertAt(symbol, index);

  @override
  void dispose() {
    feed.removeListener(notifyListeners);
    feed.dispose();
    super.dispose();
  }
}
