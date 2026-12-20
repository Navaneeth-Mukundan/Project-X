import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../shared/stores/watchlist_store.dart';
import '../auth/auth_service.dart';
import '../network/api_client.dart';
import '../router/deep_links.dart';
import '../storage/prefs.dart';
import 'push_service.dart';

/// M9 in one place. Owns the rules, leaves the plumbing to [PushService]:
///
/// - Permission is asked once, right after the first star on a stock, never on
///   launch. If they say no, we do not ask again; the Notifications screen can.
/// - The FCM token goes to `POST /devices` on login (once the email is
///   verified), after every token refresh, and leaves with `DELETE /devices`
///   on logout.
/// - A tapped notification becomes a deep link for [DeepLinks].
class PushCoordinator extends ChangeNotifier {
  PushCoordinator({
    required PushService push,
    required ApiClient api,
    required AuthService auth,
    required WatchlistStore watchlist,
    required PrefsStore prefs,
    required DeepLinks links,
  })  : _push = push,
        _api = api,
        _auth = auth,
        _watchlist = watchlist,
        _prefs = prefs,
        _links = links;

  final PushService _push;
  final ApiClient _api;
  final AuthService _auth;
  final WatchlistStore _watchlist;
  final PrefsStore _prefs;
  final DeepLinks _links;

  static const askedKey = 'push_asked';

  PushPermission permission = PushPermission.unknown;
  String? _registered;
  final _subs = <StreamSubscription<Object?>>[];
  bool _started = false, _disposed = false;

  bool get enabled => permission == PushPermission.granted;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _push.init();
    permission = await _push.permission();
    _safeNotify();

    _subs.add(_push.opened.listen(_links.submit));
    _subs.add(_push.onTokenRefresh.listen((_) => register()));
    _subs.add(_watchlist.added.listen((_) => askAfterFirstAdd()));
    _auth.addListener(_onAuth);

    final launch = await _push.initialLink();
    if (launch != null) _links.submit(launch);
    await register();
  }

  void _onAuth() {
    if (_auth.user == null) {
      _registered = null; // the next account registers its own
    } else {
      register();
    }
  }

  /// The "ask after the first star" rule. Asks at most once in the life of the
  /// install, and only if the system has not already decided.
  Future<void> askAfterFirstAdd() async {
    if ((await _prefs.read(askedKey)) == '1') return;
    await _prefs.write(askedKey, '1');
    if (permission != PushPermission.unknown) return;
    await requestPermission();
  }

  /// Shows the system prompt (also used by the Notifications screen).
  Future<PushPermission> requestPermission() async {
    permission = await _push.requestPermission();
    _safeNotify();
    if (enabled) await register();
    return permission;
  }

  /// Saves the token with the backend. Needs a signed-in, email-verified user
  /// and permission. Quiet when something is missing or the network is down:
  /// the next login, refresh or app start tries again.
  Future<void> register() async {
    if (kDebugMode && enabled) {
      // Handy for "Send test message" in the Firebase console (debug builds only).
      debugPrint('FCM token: ${await _push.token()}');
    }
    final user = _auth.user;
    if (user == null || !user.emailVerified || !enabled) return;
    final token = await _push.token();
    if (token == null || token == _registered) return;
    try {
      await _api.post<void>(
        '/devices',
        body: {'token': token, 'platform': defaultTargetPlatform.name},
        parser: ignoreBody,
      );
      _registered = token;
    } catch (e) {
      debugPrint('Could not save push token: $e');
    }
  }

  /// Logout: take this phone off the account's list, then forget the token.
  Future<void> unregister() async {
    final token = _registered ?? await _push.token();
    _registered = null;
    if (token != null) {
      try {
        await _api.delete<void>('/devices', body: {'token': token}, parser: ignoreBody);
      } catch (e) {
        debugPrint('Could not remove push token: $e');
      }
    }
    await _push.deleteToken();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuth);
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
