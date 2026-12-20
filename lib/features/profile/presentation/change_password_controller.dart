import '../../../core/auth/auth_service.dart';
import '../../auth/domain/validators.dart';
import '../../auth/presentation/auth_form_controller.dart';

/// Profile → Account → Change password (email accounts). Asks for the current
/// password first; Firebase checks it again before it accepts the new one.
class ChangePasswordController extends AuthFormController {
  ChangePasswordController(this._auth);
  final AuthService _auth;

  String current = '', next = '', confirm = '';
  String? currentError, nextError, confirmError;

  String get hint => next.isEmpty ? '' : strengthHint(next);
  PasswordStrength get strength => passwordStrength(next);

  void setCurrent(String v) {
    current = v;
    currentError = null;
    changed();
  }

  void setNext(String v) {
    next = v;
    nextError = null;
    changed();
  }

  void setConfirm(String v) {
    confirm = v;
    confirmError = null;
    changed();
  }

  /// True when the password was changed.
  Future<bool> submit() async {
    currentError = current.isEmpty ? 'Enter your current password' : null;
    nextError = next.length < minPasswordLength
        ? 'Use at least $minPasswordLength characters'
        : next == current
            ? 'Pick a different password from the current one'
            : null;
    confirmError = confirm != next ? 'The two passwords do not match' : null;
    if (currentError != null || nextError != null || confirmError != null) {
      changed();
      return false;
    }
    final ok = await run(() => _auth.changePassword(current: current, next: next));
    if (!ok && failure == AuthFailure.wrongPassword) {
      currentError = 'That is not your current password';
      error = null;
      changed();
    }
    return ok;
  }
}
