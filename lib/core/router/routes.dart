abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const verifyEmail = '/verify-email';
  static const forgotPassword = '/forgot-password';
  static const setup = '/setup';
  static const update = '/update';
  static const maintenance = '/maintenance';
  static const home = '/home';
  static const watchlist = '/watchlist';
  static const alerts = '/alerts';
  static const profile = '/profile';
  static const search = '/search';
  static const gallery = '/gallery'; // dev only
  static String company(String symbol) => '/company/${Uri.encodeComponent(symbol)}';
}
