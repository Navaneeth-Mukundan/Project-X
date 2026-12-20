import '../../../core/auth/auth_service.dart';
import '../domain/validators.dart';
import 'auth_form_controller.dart';

class LoginController extends AuthFormController {
  LoginController(this._auth);
  final AuthService _auth;

  String email = '';
  String password = '';
  String? emailError, passwordError;

  void setEmail(String v) {
    email = v;
    emailError = null;
    error = null;
    changed();
  }

  void setPassword(String v) {
    password = v;
    passwordError = null;
    error = null;
    changed();
  }

  /// The router moves on by itself once Firebase says we are signed in.
  Future<void> submit() async {
    emailError = isValidEmail(email) ? null : 'Enter a valid email';
    passwordError = password.isEmpty ? 'Enter your password' : null;
    if (emailError != null || passwordError != null) return changed();
    await run(() => _auth.signIn(email: email, password: password));
  }

  Future<void> google() => run(_auth.signInWithGoogle);
}
