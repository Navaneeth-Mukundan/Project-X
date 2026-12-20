import '../auth/auth_service.dart';
import '../gate/app_gate.dart';
import 'routes.dart';

/// Which screens a logged-out person may see.
const loggedOutRoutes = {Routes.onboarding, Routes.login, Routes.signup, Routes.forgotPassword};

/// Screens that only make sense before you are in the app. A signed-in person
/// who lands on one is sent to Home.
const _entryRoutes = {
  Routes.splash,
  Routes.onboarding,
  Routes.login,
  Routes.signup,
  Routes.forgotPassword,
  Routes.verifyEmail,
  Routes.setup,
  Routes.update,
  Routes.maintenance,
};

/// The router's redirect rule, as a plain function so it can be tested.
/// Returns where to go instead, or null to stay.
///
/// Order: wait for answers → force update → maintenance → logged out? →
/// new-account steps (verify, setup) → the app.
String? authRedirect({
  required String location,
  required bool authReady,
  required bool flagLoaded,
  required bool onboarded,
  required AuthUser? user,
  required bool verifyStep,
  bool setupStep = false,
  bool gateLoaded = true,
  GateStatus gate = GateStatus.ok,
}) {
  // Wait on the splash until Firebase and the gate have answered. Logged-out
  // people also wait for the saved onboarding flag; signed-in people never do.
  if (!authReady || !gateLoaded || (user == null && !flagLoaded)) {
    return location == Routes.splash ? null : Routes.splash;
  }

  // The gate comes before everything, signed in or not.
  if (gate == GateStatus.updateRequired) return location == Routes.update ? null : Routes.update;
  if (gate == GateStatus.maintenance) return location == Routes.maintenance ? null : Routes.maintenance;

  if (user == null) {
    if (location == Routes.splash || location == Routes.update || location == Routes.maintenance) {
      return onboarded ? Routes.login : Routes.onboarding;
    }
    if (loggedOutRoutes.contains(location)) {
      // First launch: the intro comes before the login screens.
      if (!onboarded && location != Routes.onboarding) return Routes.onboarding;
      return null;
    }
    return onboarded ? Routes.login : Routes.onboarding;
  }

  // Signed in. A brand-new account sees "Check your inbox", then setup, once.
  if (verifyStep) return location == Routes.verifyEmail ? null : Routes.verifyEmail;
  if (setupStep) return location == Routes.setup ? null : Routes.setup;
  return _entryRoutes.contains(location) ? Routes.home : null;
}
