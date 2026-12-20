/// Where the person saw the wrong number.
enum ReportScreen {
  company('Company screen'),
  home('Home'),
  watchlist('Watchlist'),
  alerts('Alerts');

  const ReportScreen(this.label);
  final String label;
}
