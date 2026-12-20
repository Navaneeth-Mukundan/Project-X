import '../../../core/auth/auth_service.dart';
import '../domain/validators.dart';
import 'auth_form_controller.dart';

class ForgotPasswordController extends AuthFormController {
  ForgotPasswordController(this._auth);
  final AuthService _auth;

  String email = '';
  String? emailError;
  bool sent = false;

  void setEmail(String v) {
    email = v;
    emailError = null;
    error = null;
    changed();
  }

  Future<void> submit() async {
    emailError = isValidEmail(email) ? null : 'Enter a valid email';
    if (emailError != null) return changed();
    sent = await run(() => _auth.sendPasswordReset(email));
    changed();
  }
}
