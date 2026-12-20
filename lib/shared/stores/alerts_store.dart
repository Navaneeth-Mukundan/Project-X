import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../core/storage/prefs.dart';
import '../models/alerts.dart';

enum CreateAlertResult { created, limitReached, duplicate }

/// Alerts saved on the phone: Active (can be switched on/off) and History
/// (fired). Step 7 moves this to the backend, which checks prices and sends
/// the push; the screens keep reading the same shape.
class AlertsStore extends ChangeNotifier {
  AlertsStore(this._prefs, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;
  final PrefsStore _prefs;
  final DateTime Function() _now;

  static const _kAlerts = 'alerts';
  static const _kSeen = 'alerts_history_seen_at';
  static const _kNote = 'alerts_delay_note_seen';

  /// Not-yet-fired alerts allowed per user (on or off). Protects the backend.
  static const maxActive = 20;

  var _all = <PriceAlert>[];
  DateTime? _historySeenAt;
  bool _delayNoteSeen = false;
  int _seq = 0;

  /// Newest first.
  List<PriceAlert> get active =>
      _all.where((a) => a.firedAt == null).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Most recently fired first.
  List<PriceAlert> get history =>
      _all.where((a) => a.firedAt != null).toList()..sort((a, b) => b.firedAt!.compareTo(a.firedAt!));

  int get activeCount => _all.where((a) => a.firedAt == null).length;
  bool get isFull => activeCount >= maxActive;

  /// Alerts that fired since the user last looked at History (Home bell dot).
  int get unread {
    final seen = _historySeenAt;
    return history.where((a) => seen == null || a.firedAt!.isAfter(seen)).length;
  }

  /// "Prices are delayed 15 min…" is explained once, then hidden.
  bool get delayNoteSeen => _delayNoteSeen;

  Future<void> load() async {
    try {
      final s = await _prefs.read(_kAlerts);
      if (s != null) {
        final loaded = <PriceAlert>[];
        for (final e in jsonDecode(s) as List) {
          try {
            loaded.add(PriceAlert.fromJson(e as Map<String, dynamic>));
          } catch (_) {/* skip one bad entry, keep the rest */}
        }
        _all = loaded;
      }
      final seen = await _prefs.read(_kSeen);
      if (seen != null) _historySeenAt = DateTime.tryParse(seen);
      _delayNoteSeen = (await _prefs.read(_kNote)) == '1';
    } catch (_) {/* corrupt prefs = start empty */}
    notifyListeners();
  }

  CreateAlertResult create({
    required String symbol,
    String name = '',
    required AlertType type,
    double? value,
  }) {
    final sym = symbol.toUpperCase();
    if (isFull) return CreateAlertResult.limitReached;
    final dup = _all.any((a) => a.firedAt == null && a.symbol == sym && a.type == type && a.value == value);
    if (dup) return CreateAlertResult.duplicate;
    _all = [
      ..._all,
      PriceAlert(
        id: 'a${_now().microsecondsSinceEpoch}_${_seq++}',
        symbol: sym,
        name: name,
        type: type,
        value: value,
        createdAt: _now().toUtc(),
      ),
    ];
    _delayNoteSeen = true; // they have seen the sheet's note by now
    _prefs.write(_kNote, '1');
    _save();
    return CreateAlertResult.created;
  }

  void setActive(String id, bool on) {
    _all = [for (final a in _all) a.id == id ? a.copyWith(active: on) : a];
    _save();
  }

  /// Deletes an alert and returns it, so the screen can offer Undo.
  PriceAlert? remove(String id) {
    final i = _all.indexWhere((a) => a.id == id);
    if (i < 0) return null;
    final gone = _all[i];
    _all = [..._all]..removeAt(i);
    _save();
    return gone;
  }

  /// Undo for [remove]. False if the limit was reached in the meantime.
  bool restore(PriceAlert a) {
    if (_all.any((e) => e.id == a.id)) return true;
    if (a.firedAt == null && isFull) return false;
    _all = [..._all, a];
    _save();
    return true;
  }

  /// Moves an active alert to History. Today only the dev gallery calls this;
  /// from step 7 it is the backend's push that does.
  void fire(String id, {String? note}) {
    _all = [
      for (final a in _all)
        a.id == id && a.firedAt == null ? a.copyWith(firedAt: _now().toUtc(), firedNote: note) : a
    ];
    _save();
  }

  /// The user opened History: everything in it counts as seen.
  void markHistorySeen() {
    if (unread == 0) return;
    _historySeenAt = _now().toUtc();
    _prefs.write(_kSeen, _historySeenAt!.toIso8601String());
    notifyListeners();
  }

  void dismissDelayNote() {
    _delayNoteSeen = true;
    _prefs.write(_kNote, '1');
    notifyListeners();
  }

  /// Log out, and the dev gallery.
  void clearAll() {
    _all = [];
    _historySeenAt = null;
    _prefs.remove(_kSeen);
    _save();
  }

  void _save() {
    _prefs.write(_kAlerts, jsonEncode([for (final a in _all) a.toJson()]));
    notifyListeners();
  }
}
