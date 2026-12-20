import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../core/storage/prefs.dart';

class ViewedStock {
  const ViewedStock(this.symbol, this.name, this.sector);
  final String symbol, name, sector;

  Map<String, dynamic> toJson() => {'symbol': symbol, 'name': name, 'sector': sector};
  factory ViewedStock.fromJson(Map<String, dynamic> j) =>
      ViewedStock(j['symbol'] as String, j['name'] as String, (j['sector'] as String?) ?? '');
}

/// Recent searches (text) and recently viewed companies. Local only.
class RecentStore extends ChangeNotifier {
  RecentStore(this._prefs);
  final PrefsStore _prefs;

  static const _kSearches = 'recent_searches';
  static const _kViewed = 'recently_viewed';
  static const maxSearches = 8;
  static const maxViewed = 10;

  List<String> searches = [];
  List<ViewedStock> viewed = [];

  Future<void> load() async {
    try {
      final s = await _prefs.read(_kSearches);
      if (s != null) searches = (jsonDecode(s) as List).cast<String>();
      final v = await _prefs.read(_kViewed);
      if (v != null) {
        viewed = [
          for (final e in jsonDecode(v) as List) ViewedStock.fromJson(e as Map<String, dynamic>)
        ];
      }
    } catch (_) {/* corrupt prefs = start empty */}
    notifyListeners();
  }

  /// Log out: forget searches and recently viewed on this phone.
  void clearAll() {
    searches = [];
    viewed = [];
    _prefs.remove(_kSearches);
    _prefs.remove(_kViewed);
    notifyListeners();
  }

  void addSearch(String q) {
    final t = q.trim();
    if (t.length < 2) return;
    searches = [t, ...searches.where((e) => e.toLowerCase() != t.toLowerCase())]
        .take(maxSearches)
        .toList();
    _prefs.write(_kSearches, jsonEncode(searches));
    notifyListeners();
  }

  void clearSearches() {
    searches = [];
    _prefs.remove(_kSearches);
    notifyListeners();
  }

  void addViewed(ViewedStock s) {
    viewed = [s, ...viewed.where((e) => e.symbol != s.symbol)].take(maxViewed).toList();
    _prefs.write(_kViewed, jsonEncode([for (final e in viewed) e.toJson()]));
    notifyListeners();
  }
}
