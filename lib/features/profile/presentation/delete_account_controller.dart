import '../../../core/auth/auth_service.dart';
import '../../../core/auth/session_service.dart';
import '../../../core/network/api_error.dart';
import '../../auth/presentation/auth_form_controller.dart';

/// Profile → Delete account. The person types DELETE; email accounts also
/// enter their password, Google accounts sign in with Google again. Only then
/// does [SessionService.deleteAccount] run.
class DeleteAccountController extends AuthFormController {
  DeleteAccountController(this._auth, this._session);
  final AuthService _auth;
  final SessionService _session;

  static const word = 'DELETE';

  String typed = '', password = '';
  String? typedError, passwordError;

  bool get needsPassword => _auth.user?.method == SignInMethod.password;
  bool get confirmed => typed.trim() == word;

  void setTyped(String v) {
    typed = v;
    typedError = null;
    changed();
  }

  void setPassword(String v) {
    password = v;
    passwordError = null;
    changed();
  }

  /// True when the account is gone (the router then shows the Login screen).
  Future<bool> delete() async {
    typedError = confirmed ? null : 'Type $word in capital letters to confirm';
    passwordError = needsPassword && password.isEmpty ? 'Enter your password' : null;
    if (typedError != null || passwordError != null) {
      changed();
      return false;
    }
    bool wrongPassword = false;
    final ok = await run(() async {
      try {
        await _session.deleteAccount(password: needsPassword ? password : null);
      } on AppException catch (e) {
        // Our server said no: nothing was deleted. Say so in plain words.
        throw AuthException(e.error == AppError.offline ? e.userMessage : 'We could not delete your account just now. Nothing was removed. Please try again.');
      } on AuthException catch (e) {
        wrongPassword = e.kind == AuthFailure.wrongPassword;
        rethrow;
      }
    });
    if (!ok && wrongPassword) {
      passwordError = 'That is not your password';
      error = null;
      changed();
    }
    return ok;
  }
}
