import 'package:flutter/foundation.dart';
import '../network/api_client.dart';
import 'auth_service.dart';

/// The backend's view of the signed-in user (`POST /session`).
class SessionUser {
  const SessionUser({
    required this.id,
    required this.firstName,
    required this.email,
    required this.isNew,
    this.createdAt,
  });
  final String id, firstName, email;
  final bool isNew;

  /// "Member since".
  final DateTime? createdAt;

  factory SessionUser.fromJson(Map<String, dynamic> json) {
    final u = (json['user'] as Map).cast<String, dynamic>();
    return SessionUser(
      id: u['id'] as String,
      firstName: (u['firstName'] as String?) ?? '',
      email: (u['email'] as String?) ?? '',
      isNew: (json['isNewUser'] as bool?) ?? false,
      createdAt: DateTime.tryParse((u['createdAt'] as String?) ?? ''),
    );
  }
}

/// Starts and ends the signed-in session.
///
/// Login: calls `POST /session` once per account. If that fails the app still
/// works (never blocks on it) and the first name falls back to the Firebase one.
/// Logout (however it happens, including a refused token): runs [onLoggedOut]
/// so the cache, watchlist, alerts, recents and the socket are wiped.
class SessionService extends ChangeNotifier {
  SessionService({
    required AuthService auth,
    required ApiClient api,
    required Future<void> Function() onLoggedOut,
    Future<void> Function()? beforeLogOut,
  })  : _auth = auth,
        _api = api,
        _onLoggedOut = onLoggedOut,
        _beforeLogOut = beforeLogOut {
    _auth.addListener(_onAuth);
    _onAuth();
  }

  final AuthService _auth;
  final ApiClient _api;
  final Future<void> Function() _onLoggedOut;

  /// Runs while the token still works (take this phone off the push list).
  final Future<void> Function()? _beforeLogOut;
  String? _uid;
  SessionUser? me;
  bool _disposed = false;

  /// Best name for greetings: the server's, else Firebase's, else empty.
  String get firstName => me?.firstName ?? _auth.user?.firstName ?? '';

  /// The Log out button: push token off the account, then sign out. Signing
  /// out wipes the cache and local stores through [onLoggedOut].
  Future<void> logOut() async {
    await _runBefore();
    await _auth.signOut();
  }

  /// Delete account, in an order that cannot strand anyone:
  /// 1. prove it is them (throws, nothing touched, if they cannot),
  /// 2. take the push token off the account,
  /// 3. `DELETE /me` (the backend removes user, watchlist, alerts),
  /// 4. delete the Firebase account, which signs out and wipes this phone.
  /// Throws [AuthException] or [AppException]; the person sees plain words.
  Future<void> deleteAccount({String? password}) async {
    await _auth.reauthenticate(password: password);
    await _runBefore();
    await _api.delete<void>('/me', parser: ignoreBody);
    await _auth.deleteAccount();
  }

  Future<void> _runBefore() async {
    try {
      await _beforeLogOut?.call();
    } catch (_) {/* never block a logout on this */}
  }

  void _onAuth() {
    final u = _auth.user;
    if (u != null && u.uid != _uid) {
      _uid = u.uid;
      _start(u);
    } else if (u == null && _uid != null) {
      _uid = null;
      me = null;
      notifyListeners();
      _onLoggedOut();
    }
  }

  Future<void> _start(AuthUser u) async {
    try {
      final json = await _api.post<Map<String, dynamic>>(
        '/session',
        body: {'name': u.name, 'email': u.email, 'method': u.method.name},
        parser: asJsonMap,
      );
      if (_disposed || _uid != u.uid) return;
      me = SessionUser.fromJson(json);
      notifyListeners();
    } catch (_) {/* the app works without it */}
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuth);
    super.dispose();
  }
}
