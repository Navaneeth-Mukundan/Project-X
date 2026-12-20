import 'package:flutter/foundation.dart';
import '../network/api_client.dart' show TokenProvider;

enum SignInMethod { password, google }

class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.emailVerified,
    required this.method,
    this.createdAt,
  });
  final String uid;
  final String email;
  final String name;
  final bool emailVerified;
  final SignInMethod method;

  /// When the account was made ("Member since"). Null if Firebase did not say.
  final DateTime? createdAt;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;
}

/// An auth failure with words a person can read. Never a Firebase code.
class AuthException implements Exception {
  const AuthException(this.message, {this.kind = AuthFailure.other});
  final String message;
  final AuthFailure kind;
  @override
  String toString() => message;
}

enum AuthFailure { offline, cancelled, wrongPassword, noAccount, emailInUse, weakPassword, tooManyAttempts, disabled, invalidEmail, other }

/// Sign-in state for the whole app. A [ChangeNotifier] so the router can
/// re-run its redirect when the user signs in or out. Also hands the API
/// client the Firebase ID token.
abstract class AuthService extends ChangeNotifier implements TokenProvider {
  /// False until the first answer from Firebase (the splash waits for it).
  bool get ready;
  AuthUser? get user;

  /// Set after sign-up, so the router sends the new user to "Check your inbox"
  /// once. Cleared by [finishVerifyStep].
  bool get needsVerifyStep;
  void finishVerifyStep();

  /// New accounts (email sign-up, or a first Google sign-in) see the
  /// first-time setup once: name, and how they invest. Cleared by [finishSetup].
  bool get needsSetup;
  void finishSetup();
  Future<void> updateName(String name);

  Future<void> signUp({required String name, required String email, required String password});
  Future<void> signIn({required String email, required String password});
  Future<void> signInWithGoogle();
  Future<void> sendPasswordReset(String email);
  Future<void> resendVerification();

  /// Reloads the account from Firebase; true if the email is now verified.
  Future<bool> checkVerified();
  Future<void> signOut();

  /// Email accounts only: checks [current], then sets [next].
  Future<void> changePassword({required String current, required String next});

  /// Proves it is really them before something sensitive (deleting the
  /// account): the password for email accounts, a fresh Google sign-in for
  /// Google ones. Throws [AuthException].
  Future<void> reauthenticate({String? password});

  /// Deletes the Firebase account and signs out. Call [reauthenticate] first.
  Future<void> deleteAccount();
}
