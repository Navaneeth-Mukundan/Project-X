import 'package:flutter/foundation.dart';
import '../network/api_client.dart';
import 'auth_service.dart';

/// The backend's view of the signed-in user (`POST /session`).
class SessionUser {
  const SessionUser({required this.id, required this.firstName, required this.email, required this.isNew});
  final String id, firstName, email;
  final bool isNew;

  factory SessionUser.fromJson(Map<String, dynamic> json) {
    final u = (json['user'] as Map).cast<String, dynamic>();
    return SessionUser(
      id: u['id'] as String,
      firstName: (u['firstName'] as String?) ?? '',
      email: (u['email'] as String?) ?? '',
      isNew: (json['isNewUser'] as bool?) ?? false,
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
  SessionService({required AuthService auth, required ApiClient api, required Future<void> Function() onLoggedOut})
      : _auth = auth,
        _api = api,
        _onLoggedOut = onLoggedOut {
    _auth.addListener(_onAuth);
    _onAuth();
  }

  final AuthService _auth;
  final ApiClient _api;
  final Future<void> Function() _onLoggedOut;
  String? _uid;
  SessionUser? me;
  bool _disposed = false;

  /// Best name for greetings: the server's, else Firebase's, else empty.
  String get firstName => me?.firstName ?? _auth.user?.firstName ?? '';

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
