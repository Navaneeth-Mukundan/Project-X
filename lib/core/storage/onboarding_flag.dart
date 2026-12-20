import 'package:flutter/foundation.dart';
import 'prefs.dart';

/// Has this phone seen onboarding? First launch only. The router waits for
/// [loaded] so a returning user is never flashed the intro cards.
class OnboardingFlag extends ChangeNotifier {
  OnboardingFlag(this._prefs);
  final PrefsStore _prefs;
  static const _key = 'onboarding_done';

  bool loaded = false;
  bool done = false;

  Future<void> load() async {
    done = (await _prefs.read(_key)) == '1';
    loaded = true;
    notifyListeners();
  }

  Future<void> markDone() async {
    done = true;
    notifyListeners();
    await _prefs.write(_key, '1');
  }
}
