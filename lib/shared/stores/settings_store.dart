import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../core/auth/auth_service.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/prefs.dart';
import '../models/settings.dart';

/// Settings that live on the phone and (for notification choices) on the
/// account: `GET/PATCH /me`.
///
/// The phone is always the first answer, so a switch flips at once and works
/// offline. A change that could not reach the server is remembered ([_dirty])
/// and sent on the next login or app start; the server's copy only replaces the
/// phone's when there is nothing waiting to be sent.
class SettingsStore extends ChangeNotifier {
  SettingsStore(this._prefs, this._api, this._auth) {
    _auth.addListener(_onAuth);
  }

  final PrefsStore _prefs;
  final ApiClient _api;
  final AuthService _auth;
  static const _key = 'settings_v1';

  NotificationPrefs notifications = const NotificationPrefs();
  AppPreferences preferences = const AppPreferences();
  bool _dirty = false;
  bool _disposed = false;
  String? _syncedFor;
  bool _hasLoaded = false;

  Future<void> load() async {
    try {
      final s = await _prefs.read(_key);
      if (s != null) {
        final j = jsonDecode(s) as Map<String, dynamic>;
        notifications = NotificationPrefs.fromJson((j['notifications'] as Map?)?.cast<String, dynamic>() ?? const {});
        preferences = AppPreferences.fromJson((j['preferences'] as Map?)?.cast<String, dynamic>() ?? const {});
        _dirty = j['dirty'] == true;
      }
    } catch (_) {/* corrupt prefs = defaults */}
    _hasLoaded = true;
    _notify();
    _onAuth();
  }

  void _onAuth() {
    final u = _auth.user;
    if (u == null) {
      _syncedFor = null;
    } else if (_syncedFor != u.uid && _hasLoaded) {
      _syncedFor = u.uid;
      sync();
    }
  }

  /// Sends waiting changes, or else takes the server's notification choices.
  /// Never throws: offline just means "later".
  Future<void> sync() async {
    try {
      if (_dirty) {
        await _api.patch<void>('/me', body: {'prefs': notifications.toJson()}, parser: ignoreBody);
        _dirty = false;
      } else {
        final json = await _api.get<Map<String, dynamic>>('/me', parser: asJsonMap);
        final p = json['prefs'];
        if (p is Map) notifications = NotificationPrefs.fromJson(p.cast<String, dynamic>());
      }
      await _save();
      _notify();
    } catch (e) {
      debugPrint('Settings sync skipped: $e');
    }
  }

  Future<void> setNotifications(NotificationPrefs next) async {
    if (next == notifications) return;
    notifications = next;
    _dirty = true;
    _notify();
    await _save();
    try {
      await _api.patch<void>('/me', body: {'prefs': next.toJson()}, parser: ignoreBody);
      if (notifications == next) _dirty = false;
      await _save();
    } catch (_) {/* stays dirty, sent on the next sync */}
  }

  Future<void> setPreferences(AppPreferences next) async {
    preferences = next;
    _notify();
    await _save();
  }

  /// Log out: back to defaults.
  void clearAll() {
    notifications = const NotificationPrefs();
    preferences = const AppPreferences();
    _dirty = false;
    _prefs.remove(_key);
    _notify();
  }

  Future<void> _save() => _prefs.write(
        _key,
        jsonEncode({
          'notifications': notifications.toJson(),
          'preferences': preferences.toJson(),
          'dirty': _dirty,
        }),
      );

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuth);
    super.dispose();
  }
}
