import 'dart:async';
import '../../../core/auth/auth_service.dart';
import 'auth_form_controller.dart';

/// "Check your inbox": Resend with a 60 second cooldown, and "I've verified".
class VerifyEmailController extends AuthFormController {
  VerifyEmailController(this._auth, {this.cooldown = const Duration(seconds: 60)}) {
    _startCooldown(); // the sign-up just sent one
  }
  final AuthService _auth;
  final Duration cooldown;

  int secondsLeft = 0;
  String? notice;
  Timer? _timer;

  String get email => _auth.user?.email ?? '';
  bool get canResend => secondsLeft == 0 && !busy;

  void _startCooldown() {
    secondsLeft = cooldown.inSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      secondsLeft = (secondsLeft - 1).clamp(0, cooldown.inSeconds);
      if (secondsLeft == 0) t.cancel();
      changed();
    });
  }

  Future<void> resend() async {
    if (!canResend) return;
    notice = null;
    final ok = await run(_auth.resendVerification);
    if (ok) {
      notice = 'Sent again. It can take a minute to arrive.';
      _startCooldown();
      changed();
    }
  }

  /// True when the email is verified and the screen can close.
  Future<bool> checkVerified() async {
    notice = null;
    var verified = false;
    final ok = await run(() async => verified = await _auth.checkVerified());
    if (ok && !verified) {
      notice = 'Not verified yet. Open the link in the email, then tap again.';
      changed();
    }
    if (ok && verified) _auth.finishVerifyStep();
    return ok && verified;
  }

  /// Browsing is allowed while unverified (alerts and push need it later).
  void skip() => _auth.finishVerifyStep();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
