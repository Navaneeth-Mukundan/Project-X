import '../../../core/auth/auth_service.dart';
import '../../../features/auth/presentation/auth_form_controller.dart';

/// Profile → Account: change the display name.
class AccountController extends AuthFormController {
  AccountController(this._auth) : name = _auth.user?.name ?? '';
  final AuthService _auth;

  String name;
  String? nameError;
  bool saved = false;

  bool get hasChanges => name.trim() != (_auth.user?.name ?? '');

  void setName(String v) {
    name = v;
    nameError = null;
    saved = false;
    changed();
  }

  /// True when the name was saved.
  Future<bool> save() async {
    if (name.trim().isEmpty) {
      nameError = 'Enter your name';
      changed();
      return false;
    }
    final ok = await run(() => _auth.updateName(name.trim()));
    saved = ok;
    if (ok) name = name.trim();
    changed();
    return ok;
  }
}
