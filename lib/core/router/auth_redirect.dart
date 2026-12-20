import '../auth/auth_service.dart';
import 'routes.dart';

/// Which screens a logged-out person may see.
const loggedOutRoutes = {Routes.onboarding, Routes.login, Routes.signup, Routes.forgotPassword};

/// The router's redirect rule, as a plain function so it can be tested.
/// Returns where to go instead, or null to stay.
String? authRedirect({
  required String location,
  required bool authReady,
  required bool flagLoaded,
  required bool onboarded,
  required AuthUser? user,
  required bool verifyStep,
}) {
  // Wait on the splash until Firebase has answered. Logged-out people also
  // wait for the saved onboarding flag; signed-in people never need it.
  if (!authReady || (user == null && !flagLoaded)) return location == Routes.splash ? null : Routes.splash;

  if (user == null) {
    if (location == Routes.splash) return onboarded ? Routes.login : Routes.onboarding;
    if (loggedOutRoutes.contains(location)) {
      // First launch: the intro comes before the login screens.
      if (!onboarded && location != Routes.onboarding) return Routes.onboarding;
      return null;
    }
    return onboarded ? Routes.login : Routes.onboarding;
  }

  // Signed in. A brand-new account sees "Check your inbox" once.
  if (verifyStep) return location == Routes.verifyEmail ? null : Routes.verifyEmail;
  const authScreens = {Routes.splash, Routes.onboarding, Routes.login, Routes.signup, Routes.forgotPassword, Routes.verifyEmail};
  return authScreens.contains(location) ? Routes.home : null;
}
