import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/alerts/presentation/alerts_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/setup_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/verify_email_screen.dart';
import '../../features/company/presentation/company_screen.dart';
import '../../features/gallery/gallery_screen.dart';
import '../../features/gate/presentation/gate_screens.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/learn/presentation/glossary_screen.dart';
import '../../features/profile/presentation/about_screen.dart';
import '../../features/profile/presentation/account_screen.dart';
import '../../features/profile/presentation/delete_account_screen.dart';
import '../../features/profile/presentation/help_screens.dart';
import '../../features/profile/presentation/notifications_screen.dart';
import '../../features/profile/presentation/preferences_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../features/watchlist/presentation/watchlist_screen.dart';
import '../auth/auth_service.dart';
import '../gate/app_gate.dart';
import '../storage/onboarding_flag.dart';
import 'auth_redirect.dart';
import 'routes.dart';

/// Where [location] would be sent right now (null = it can open as is).
/// Also answers "is the app ready for this deep link yet?".
String? redirectFor(
  String location, {
  required AuthService auth,
  required OnboardingFlag onboarding,
  required AppGate gate,
}) =>
    authRedirect(
      location: location,
      authReady: auth.ready,
      flagLoaded: onboarding.loaded,
      onboarded: onboarding.done,
      user: auth.user,
      verifyStep: auth.needsVerifyStep,
      setupStep: auth.needsSetup,
      gateLoaded: gate.loaded,
      gate: gate.status,
    );

/// 4 tabs in a StatefulShellRoute (each keeps its own stack and scroll
/// position). Search and Company sit on the root navigator, so they open
/// full screen on top of any tab. Always reach them with `push`, never `go`:
/// push keeps the screen underneath alive, which is what lets Search keep its
/// query when you come back from a company.
///
/// Logged-out people only reach onboarding and the login screens: [authRedirect]
/// runs again whenever sign-in state or the onboarding flag changes.
GoRouter buildRouter({
  String initialLocation = Routes.splash,
  required AuthService auth,
  required OnboardingFlag onboarding,
  required AppGate gate,
  void Function(String link)? onLink,
}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  late final GoRouter router;
  router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: Listenable.merge([auth, onboarding, gate]),
    redirect: (_, state) {
      // Android can hand a projectx:// link straight to the router (warm
      // start). It is not a screen: pass it to DeepLinks and stay where we are.
      if (state.uri.scheme == 'projectx') {
        onLink?.call(state.uri.toString());
        final here = router.routerDelegate.currentConfiguration.uri.path;
        return here.isEmpty || here == '/' ? Routes.splash : here;
      }
      return redirectFor(state.uri.path, auth: auth, onboarding: onboarding, gate: gate);
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.signup, builder: (_, _) => const SignUpScreen()),
      GoRoute(path: Routes.verifyEmail, builder: (_, _) => const VerifyEmailScreen()),
      GoRoute(path: Routes.setup, builder: (_, _) => const SetupScreen()),
      GoRoute(path: Routes.update, builder: (_, _) => const UpdateScreen()),
      GoRoute(path: Routes.maintenance, builder: (_, _) => const MaintenanceScreen()),
      GoRoute(path: Routes.forgotPassword, builder: (_, _) => const ForgotPasswordScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.watchlist, builder: (_, _) => const WatchlistScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.alerts, builder: (_, _) => const AlertsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              builder: (_, _) => const ProfileScreen(),
              routes: [
                GoRoute(path: 'account', builder: (_, _) => const AccountScreen()),
                GoRoute(path: 'change-password', builder: (_, _) => const ChangePasswordScreen()),
                GoRoute(path: 'notifications', builder: (_, _) => const NotificationsScreen()),
                GoRoute(path: 'preferences', builder: (_, _) => const PreferencesScreen()),
                GoRoute(
                  path: 'help',
                  builder: (_, _) => const HelpScreen(),
                  routes: [
                    GoRoute(path: 'glossary', builder: (_, _) => const GlossaryScreen()),
                    GoRoute(path: 'contact', builder: (_, _) => const ContactScreen()),
                    GoRoute(
                      path: 'report',
                      builder: (_, state) => ReportDataScreen(
                        symbol: state.uri.queryParameters['symbol'] ?? '',
                        metric: state.uri.queryParameters['metric'] ?? '',
                      ),
                    ),
                  ],
                ),
                GoRoute(path: 'about', builder: (_, _) => const AboutScreen()),
                GoRoute(path: 'delete', builder: (_, _) => const DeleteAccountScreen()),
              ],
            ),
          ]),
        ],
      ),
      GoRoute(
        path: Routes.search,
        parentNavigatorKey: rootKey,
        builder: (_, _) => const SearchScreen(),
      ),
      GoRoute(
        path: '/company/:symbol',
        parentNavigatorKey: rootKey,
        builder: (_, state) => CompanyScreen(symbol: state.pathParameters['symbol']!),
      ),
      // The widget gallery exists in debug builds only (Profile → About).
      if (kDebugMode)
        GoRoute(
          path: Routes.gallery,
          parentNavigatorKey: rootKey,
          builder: (_, _) => const GalleryScreen(),
        ),
    ],
  );
  return router;
}
