import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../core/storage/prefs.dart';

/// The user's watchlist: starred symbols in their own order, kept on the
/// phone. Home and the Watchlist tab both read this, so a star anywhere shows
/// up everywhere. Step 7 syncs it with the backend.
class WatchlistStore extends ChangeNotifier {
  WatchlistStore(this._prefs);
  final PrefsStore _prefs;
  static const _key = 'watchlist_symbols';

  final _symbols = <String>[];
  final _added = StreamController<String>.broadcast();

  /// Fires each time the person stars a stock (not on load, not on Undo).
  /// Push uses it to ask for notification permission after the first one.
  Stream<String> get added => _added.stream;
  List<String> get symbols => List.unmodifiable(_symbols);
  int get length => _symbols.length;
  bool contains(String symbol) => _symbols.contains(symbol.toUpperCase());

  /// Log out: forget every starred stock on this phone.
  void clearAll() {
    _symbols.clear();
    _prefs.remove(_key);
    notifyListeners();
  }

  Future<void> load() async {
    try {
      final s = await _prefs.read(_key);
      if (s != null) {
        final saved = (jsonDecode(s) as List).cast<String>();
        // Anything starred before load finished stays; saved order comes first.
        final early = _symbols.where((e) => !saved.contains(e)).toList();
        _symbols
          ..clear()
          ..addAll(saved)
          ..addAll(early);
      }
    } catch (_) {/* corrupt prefs = start empty */}
    notifyListeners();
  }

  /// Returns true if the symbol is now starred.
  bool toggle(String symbol) {
    final s = symbol.toUpperCase();
    if (_symbols.remove(s)) {
      _save();
      return false;
    }
    _symbols.add(s);
    _save();
    _added.add(s);
    return true;
  }

  /// Removes [symbol] and returns where it was (for Undo), or null if absent.
  int? remove(String symbol) {
    final i = _symbols.indexOf(symbol.toUpperCase());
    if (i < 0) return null;
    _symbols.removeAt(i);
    _save();
    return i;
  }

  /// Puts [symbol] back at [index] (Undo). No-op if already there.
  void insertAt(String symbol, int index) {
    final s = symbol.toUpperCase();
    if (_symbols.contains(s)) return;
    _symbols.insert(index.clamp(0, _symbols.length), s);
    _save();
  }

  /// Moves one symbol; [newIndex] is its final position.
  void move(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= _symbols.length) return;
    final s = _symbols.removeAt(oldIndex);
    _symbols.insert(newIndex.clamp(0, _symbols.length), s);
    _save();
  }

  void _save() {
    _prefs.write(_key, jsonEncode(_symbols));
    notifyListeners();
  }

  @override
  void dispose() {
    _added.close();
    super.dispose();
  }
}
