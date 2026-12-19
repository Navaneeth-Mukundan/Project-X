abstract final class Routes {
  static const home = '/home';
  static const watchlist = '/watchlist';
  static const alerts = '/alerts';
  static const profile = '/profile';
  static const search = '/search';
  static const gallery = '/gallery'; // dev only
  static String company(String symbol) => '/company/${Uri.encodeComponent(symbol)}';
}
