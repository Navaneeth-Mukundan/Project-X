import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../core/storage/prefs.dart';

/// Starred symbols, kept on the phone. Step 4 grows this into the real
/// watchlist (order, sync); for now it makes the star toggles consistent.
class WatchlistStore extends ChangeNotifier {
  WatchlistStore(this._prefs);
  final PrefsStore _prefs;
  static const _key = 'watchlist_symbols';

  final _symbols = <String>[];
  List<String> get symbols => List.unmodifiable(_symbols);
  bool contains(String symbol) => _symbols.contains(symbol.toUpperCase());

  Future<void> load() async {
    try {
      final s = await _prefs.read(_key);
      if (s != null) _symbols..clear()..addAll((jsonDecode(s) as List).cast<String>());
    } catch (_) {}
    notifyListeners();
  }

  /// Returns true if the symbol is now starred.
  bool toggle(String symbol) {
    final s = symbol.toUpperCase();
    final added = !_symbols.remove(s);
    if (added) _symbols.add(s);
    _prefs.write(_key, jsonEncode(_symbols));
    notifyListeners();
    return added;
  }
}
