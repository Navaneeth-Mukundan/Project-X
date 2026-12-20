import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import '../../firebase_options.dart';
import 'auth_service.dart';

/// Firebase Auth behind [AuthService]. Every Firebase error becomes an
/// [AuthException] with plain words.
class FirebaseAuthService extends AuthService {
  FirebaseAuthService({fb.FirebaseAuth? auth}) : _auth = auth ?? fb.FirebaseAuth.instance {
    // userChanges also fires after reload() and profile updates, so the
    // "email verified" flip reaches the router.
    _sub = _auth.userChanges().listen((u) {
      _user = _map(u);
      _ready = true;
      notifyListeners();
    });
  }

  final fb.FirebaseAuth _auth;
  late final StreamSubscription<fb.User?> _sub;
  AuthUser? _user;
  bool _ready = false;
  bool _verifyStep = false;
  bool _setup = false;
  Future<void>? _googleInit;

  @override
  bool get ready => _ready;
  @override
  AuthUser? get user => _user;
  @override
  bool get needsVerifyStep => _verifyStep;

  @override
  bool get needsSetup => _setup;

  @override
  void finishSetup() {
    if (!_setup) return;
    _setup = false;
    notifyListeners();
  }

  @override
  Future<void> updateName(String name) => _guard(() async {
        final u = _auth.currentUser;
        if (u == null) return;
        await u.updateDisplayName(name.trim());
        await u.reload();
        _user = _map(_auth.currentUser);
        notifyListeners();
      });

  @override
  void finishVerifyStep() {
    if (!_verifyStep) return;
    _verifyStep = false;
    notifyListeners();
  }

  static AuthUser? _map(fb.User? u) {
    if (u == null) return null;
    final google = u.providerData.any((p) => p.providerId == 'google.com');
    final email = u.email ?? '';
    return AuthUser(
      uid: u.uid,
      email: email,
      name: (u.displayName?.trim().isNotEmpty ?? false) ? u.displayName!.trim() : email.split('@').first,
      emailVerified: u.emailVerified || google,
      method: google ? SignInMethod.google : SignInMethod.password,
      createdAt: u.metadata.creationTime,
    );
  }

  @override
  Future<void> signUp({required String name, required String email, required String password}) => _guard(() async {
        final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
        final u = cred.user!;
        await u.updateDisplayName(name.trim());
        // The verification email is best effort: the account exists either way
        // and the verify screen has a Resend button.
        try {
          await u.sendEmailVerification();
        } catch (_) {}
        await u.reload();
        _verifyStep = true;
        _setup = true;
        _user = _map(_auth.currentUser);
        notifyListeners();
      });

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() => _auth.signInWithEmailAndPassword(email: email.trim(), password: password));

  @override
  Future<void> signInWithGoogle() => _guard(() async {
        _googleInit ??= GoogleSignIn.instance.initialize(serverClientId: DefaultFirebaseOptions.googleServerClientId);
        await _googleInit;
        final account = await GoogleSignIn.instance.authenticate();
        final idToken = account.authentication.idToken;
        if (idToken == null) throw const AuthException('Google did not finish signing you in. Try again.');
        final cred = await _auth.signInWithCredential(fb.GoogleAuthProvider.credential(idToken: idToken));
        if (cred.additionalUserInfo?.isNewUser ?? false) {
          _setup = true;
          notifyListeners();
        }
      });

  @override
  Future<void> sendPasswordReset(String email) => _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> resendVerification() => _guard(() async {
        final u = _auth.currentUser;
        if (u == null) throw const AuthException('Please log in again.');
        await u.sendEmailVerification();
      });

  @override
  Future<bool> checkVerified() => _guard(() async {
        final u = _auth.currentUser;
        if (u == null) return false;
        await u.reload();
        await u.getIdToken(true); // the new token carries email_verified
        _user = _map(_auth.currentUser);
        notifyListeners();
        return _user?.emailVerified ?? false;
      });

  @override
  Future<void> signOut() async {
    _verifyStep = false;
    _setup = false;
    try {
      if (_googleInit != null) await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await _auth.signOut();
  }

  @override
  Future<void> changePassword({required String current, required String next}) => _guard(() async {
        final u = _auth.currentUser;
        final email = u?.email;
        if (u == null || email == null) throw const AuthException('Please log in again.');
        await u.reauthenticateWithCredential(fb.EmailAuthProvider.credential(email: email, password: current));
        await u.updatePassword(next);
      });

  @override
  Future<void> reauthenticate({String? password}) => _guard(() async {
        final u = _auth.currentUser;
        if (u == null) throw const AuthException('Please log in again.');
        if (_user?.method == SignInMethod.google) {
          _googleInit ??= GoogleSignIn.instance.initialize(serverClientId: DefaultFirebaseOptions.googleServerClientId);
          await _googleInit;
          final account = await GoogleSignIn.instance.authenticate();
          final idToken = account.authentication.idToken;
          if (idToken == null) throw const AuthException('Google did not finish signing you in. Try again.');
          await u.reauthenticateWithCredential(fb.GoogleAuthProvider.credential(idToken: idToken));
        } else {
          final email = u.email;
          if (email == null || password == null || password.isEmpty) {
            throw const AuthException('Enter your password to continue.');
          }
          await u.reauthenticateWithCredential(fb.EmailAuthProvider.credential(email: email, password: password));
        }
      });

  @override
  Future<void> deleteAccount() => _guard(() async {
        final u = _auth.currentUser;
        if (u == null) return;
        await u.delete();
        _verifyStep = false;
        _setup = false;
        try {
          if (_googleInit != null) await GoogleSignIn.instance.signOut();
        } catch (_) {}
      });

  @override
  Future<String?> idToken({bool forceRefresh = false}) async {
    try {
      return await _auth.currentUser?.getIdToken(forceRefresh);
    } catch (_) {
      return null;
    }
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on AuthException {
      rethrow;
    } on fb.FirebaseAuthException catch (e) {
      throw mapFirebaseAuthError(e.code);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthException('Sign-in was cancelled.', kind: AuthFailure.cancelled);
      }
      throw const AuthException('Google sign-in did not work. Check your connection and try again.');
    } catch (_) {
      throw const AuthException('Something went wrong. Please try again.');
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

/// Firebase error code → words for a person. Public so it can be tested.
AuthException mapFirebaseAuthError(String code) => switch (code) {
      'network-request-failed' => const AuthException(
          'No internet. Check your connection and try again.', kind: AuthFailure.offline),
      'wrong-password' || 'invalid-credential' || 'invalid-login-credentials' => const AuthException(
          'That email or password is not right. Try again, or reset your password.',
          kind: AuthFailure.wrongPassword),
      'user-not-found' => const AuthException(
          'No account with this email. Create one instead.', kind: AuthFailure.noAccount),
      'email-already-in-use' || 'credential-already-in-use' || 'account-exists-with-different-credential' =>
        const AuthException('This email already has an account. Try logging in instead.',
            kind: AuthFailure.emailInUse),
      'weak-password' => const AuthException(
          'Pick a stronger password: at least 8 characters.', kind: AuthFailure.weakPassword),
      'too-many-requests' => const AuthException(
          'Too many tries. Wait a few minutes, then try again.', kind: AuthFailure.tooManyAttempts),
      'user-disabled' => const AuthException(
          'This account has been turned off. Contact support to get it back.', kind: AuthFailure.disabled),
      'invalid-email' => const AuthException('That email does not look right.', kind: AuthFailure.invalidEmail),
      'requires-recent-login' => const AuthException('For safety, please log in again first.'),
      _ => const AuthException('Something went wrong. Please try again.'),
    };
