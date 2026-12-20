import '../../../core/auth/auth_service.dart';
import '../../../core/storage/prefs.dart';
import 'auth_form_controller.dart';

enum InvestorLevel {
  starting('Just starting'),
  fewYears('Few years'),
  daily('Trade daily');

  const InvestorLevel(this.label);
  final String label;
}

/// First-time setup: confirm the name, optionally say how you invest.
/// Everything here can be skipped. Google sign-ups also accept the Terms.
class SetupController extends AuthFormController {
  SetupController(this._auth, this._prefs) : name = _auth.user?.name ?? '';
  final AuthService _auth;
  final PrefsStore _prefs;

  static const levelKey = 'investor_level';

  String name;
  InvestorLevel? level;
  bool accepted = false;
  String? nameError, acceptError;

  /// Email sign-ups accepted the Terms on the sign-up screen; Google ones have not.
  bool get needsTerms => _auth.user?.method == SignInMethod.google;

  void setName(String v) {
    name = v;
    nameError = null;
    changed();
  }

  void pick(InvestorLevel l) {
    level = level == l ? null : l;
    changed();
  }

  void setAccepted(bool v) {
    accepted = v;
    acceptError = null;
    changed();
  }

  /// True when setup is done.
  Future<bool> save() async {
    nameError = name.trim().isEmpty ? 'Enter your name' : null;
    acceptError = (needsTerms && !accepted) ? 'Please accept the Terms and Privacy Policy to continue' : null;
    if (nameError != null || acceptError != null) {
      changed();
      return false;
    }
    final ok = await run(() async {
      if (name.trim() != _auth.user?.name) await _auth.updateName(name.trim());
      if (level != null) await _prefs.write(levelKey, level!.name);
    });
    if (ok) _auth.finishSetup();
    return ok;
  }

  /// Skipping keeps the name we have. Google users still have to accept the Terms.
  Future<bool> skip() async {
    if (needsTerms && !accepted) {
      acceptError = 'Please accept the Terms and Privacy Policy to continue';
      changed();
      return false;
    }
    _auth.finishSetup();
    return true;
  }
}
