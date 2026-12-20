import '../../../core/auth/auth_service.dart';
import '../domain/validators.dart';
import 'auth_form_controller.dart';

class SignUpController extends AuthFormController {
  SignUpController(this._auth);
  final AuthService _auth;

  String name = '', email = '', password = '', confirm = '';
  bool accepted = false;
  String? nameError, emailError, passwordError, confirmError, acceptError;

  String get hint => password.isEmpty ? '' : strengthHint(password);
  PasswordStrength get strength => passwordStrength(password);

  void setName(String v) => _set(() {
        name = v;
        nameError = null;
      });
  void setEmail(String v) => _set(() {
        email = v;
        emailError = null;
      });
  void setPassword(String v) => _set(() {
        password = v;
        passwordError = null;
      });
  void setConfirm(String v) => _set(() {
        confirm = v;
        confirmError = null;
      });
  void setAccepted(bool v) => _set(() {
        accepted = v;
        acceptError = null;
      });

  void _set(void Function() f) {
    f();
    error = null;
    changed();
  }

  Future<void> submit() async {
    nameError = name.trim().isEmpty ? 'Enter your name' : null;
    emailError = isValidEmail(email) ? null : 'Enter a valid email';
    passwordError = password.length < minPasswordLength ? 'Use at least $minPasswordLength characters' : null;
    confirmError = confirm == password ? null : 'The passwords do not match';
    acceptError = accepted ? null : 'Please accept the Terms and Privacy Policy to continue';
    if ([nameError, emailError, passwordError, confirmError, acceptError].any((e) => e != null)) return changed();
    await run(() => _auth.signUp(name: name, email: email, password: password));
  }

  Future<void> google() => run(_auth.signInWithGoogle);
}
