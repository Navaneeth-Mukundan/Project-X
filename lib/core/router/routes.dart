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
  static const profileAccount = '/profile/account';
  static const profileChangePassword = '/profile/change-password';
  static const profileNotifications = '/profile/notifications';
  static const profilePreferences = '/profile/preferences';
  static const profileHelp = '/profile/help';
  static const profileGlossary = '/profile/help/glossary';
  static const profileContact = '/profile/help/contact';
  static const profileReport = '/profile/help/report';
  static const profileAbout = '/profile/about';
  static const profileDelete = '/profile/delete';
  static const search = '/search';
  static const gallery = '/gallery'; // debug builds only
  static String company(String symbol) => '/company/${Uri.encodeComponent(symbol)}';

  /// "Report wrong data" with the form already filled in.
  static String reportData({String? symbol, String? metric}) => Uri(
        path: profileReport,
        queryParameters: {
          if (symbol != null && symbol.isNotEmpty) 'symbol': symbol,
          if (metric != null && metric.isNotEmpty) 'metric': metric,
        },
      ).toString();
}
