import 'dart:async';
import 'auth_service.dart';

/// In-memory auth for tests and for platforms Firebase is not set up on.
/// Accepts any email and an 8+ character password; `taken@x.com` is "already
/// registered" and `nobody@x.com` has no account, so error paths can be tested.
class FakeAuthService extends AuthService {
  FakeAuthService({AuthUser? signedIn, this.latency = Duration.zero}) : _user = signedIn;

  AuthUser? _user;
  final Duration latency;
  bool _verifyStep = false;
  bool _setup = false;
  bool googleIsNew = false;
  final List<String> resets = [];
  int verificationsSent = 0;
  bool offline = false;
  bool verifiedOnServer = false;
  bool deleted = false;
  String? passwordChangedTo;
  int reauths = 0;

  static const demoUser = AuthUser(
    uid: 'u_demo',
    email: 'sam@example.com',
    name: 'Sam Patel',
    emailVerified: true,
    method: SignInMethod.password,
  );

  @override
  bool get ready => true;
  @override
  AuthUser? get user => _user;
  @override
  bool get needsVerifyStep => _verifyStep;
  @override
  void finishVerifyStep() {
    if (!_verifyStep) return;
    _verifyStep = false;
    notifyListeners();
  }

  @override
  bool get needsSetup => _setup;
  @override
  void finishSetup() {
    if (!_setup) return;
    _setup = false;
    notifyListeners();
  }

  @override
  Future<void> updateName(String name) async {
    final u = _user;
    if (u == null) return;
    _user = AuthUser(uid: u.uid, email: u.email, name: name, emailVerified: u.emailVerified, method: u.method, createdAt: u.createdAt);
    notifyListeners();
  }

  Future<void> _wait() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (offline) {
      throw const AuthException('No internet. Check your connection and try again.', kind: AuthFailure.offline);
    }
  }

  @override
  Future<void> signUp({required String name, required String email, required String password}) async {
    await _wait();
    if (email == 'taken@x.com') {
      throw const AuthException('This email already has an account. Try logging in instead.', kind: AuthFailure.emailInUse);
    }
    verificationsSent++;
    _verifyStep = true;
    _setup = true;
    _user = AuthUser(uid: 'u_new', email: email, name: name, emailVerified: false, method: SignInMethod.password);
    notifyListeners();
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _wait();
    if (email == 'nobody@x.com') {
      throw const AuthException('No account with this email. Create one instead.', kind: AuthFailure.noAccount);
    }
    if (password == 'wrongpass') {
      throw const AuthException('That password is not right. Try again, or reset it.', kind: AuthFailure.wrongPassword);
    }
    _user = AuthUser(uid: 'u_demo', email: email, name: 'Sam Patel', emailVerified: true, method: SignInMethod.password);
    notifyListeners();
  }

  @override
  Future<void> signInWithGoogle() async {
    await _wait();
    _setup = googleIsNew;
    _user = const AuthUser(uid: 'u_g', email: 'sam@gmail.com', name: 'Sam Patel', emailVerified: true, method: SignInMethod.google);
    notifyListeners();
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await _wait();
    resets.add(email);
  }

  @override
  Future<void> resendVerification() async {
    await _wait();
    verificationsSent++;
  }

  @override
  Future<bool> checkVerified() async {
    await _wait();
    final u = _user;
    if (u == null || !verifiedOnServer) return u?.emailVerified ?? false;
    _user = AuthUser(uid: u.uid, email: u.email, name: u.name, emailVerified: true, method: u.method, createdAt: u.createdAt);
    notifyListeners();
    return true;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _verifyStep = false;
    _setup = false;
    notifyListeners();
  }

  @override
  Future<void> changePassword({required String current, required String next}) async {
    await _wait();
    if (current == 'wrongpass') {
      throw const AuthException('That password is not right. Try again, or reset it.', kind: AuthFailure.wrongPassword);
    }
    if (next.length < 8) {
      throw const AuthException('Pick a stronger password: at least 8 characters.', kind: AuthFailure.weakPassword);
    }
    passwordChangedTo = next;
  }

  @override
  Future<void> reauthenticate({String? password}) async {
    await _wait();
    if (_user?.method == SignInMethod.google) {
      reauths++;
      return;
    }
    if (password == null || password.isEmpty) throw const AuthException('Enter your password to continue.');
    if (password == 'wrongpass') {
      throw const AuthException('That password is not right. Try again, or reset it.', kind: AuthFailure.wrongPassword);
    }
    reauths++;
  }

  @override
  Future<void> deleteAccount() async {
    await _wait();
    deleted = true;
    await signOut();
  }

  @override
  Future<String?> idToken({bool forceRefresh = false}) async => _user == null ? null : 'fake-token';
}
