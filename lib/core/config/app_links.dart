/// Where the app points people outside itself. Placeholders until the real
/// site and store listing exist: change them here and nowhere else.
abstract final class AppLinks {
  static const privacyPolicy = 'https://projectx.app/privacy';
  static const terms = 'https://projectx.app/terms';
  static const supportEmail = 'support@projectx.app';

  /// Used when Remote Config has no `store_url` yet.
  static const playStore = 'https://play.google.com/store/apps/details?id=com.grammers.projectx';
}
