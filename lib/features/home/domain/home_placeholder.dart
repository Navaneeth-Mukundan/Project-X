import '../../../shared/models/company.dart';
import '../../../shared/models/home.dart';
import '../../../shared/models/metric.dart';
import '../../../shared/models/search.dart';
import '../../../shared/models/status.dart';

/// Fake content with realistic text lengths for the loading skeleton.
final _t = DateTime.utc(2026, 1, 1);
Metric _m(String d, MetricUnit u) => Metric(value: 1, unit: u, display: d, source: 'NSE', asOf: _t);

final HomeData homePlaceholder = HomeData(
  user: const HomeUser(firstName: 'Name', unreadAlerts: 0),
  indices: [
    for (final n in const ['Nifty 50', 'Sensex', 'Bank Nifty'])
      IndexQuote(key: n, name: n, price: _m('24,350.10', MetricUnit.count), changePct: _m('+0.62%', MetricUnit.pct)),
  ],
  watchlist: [
    for (var i = 0; i < 3; i++)
      WatchItem(
        symbol: 'XXXX', name: 'Company name here',
        price: _m('₹1,842.60', MetricUnit.inr), changePct: _m('+1.24%', MetricUnit.pct),
        flags: 1, whyMovedSay: 'A short reason it moved today.',
      ),
  ],
  redFlags: const [
    FlaggedStock(
      symbol: 'XXXX', name: 'Company',
      flag: RedFlag(key: 'x', title: 'Flag title here', status: Status.neutral, display: 'Yes'),
    ),
  ],
  mostSearched: [
    for (var i = 0; i < 6; i++) SearchResult(symbol: 'XXXX', name: 'Name', sector: 'Sector', changePct: _m('+0.62%', MetricUnit.pct)),
  ],
  meta: Meta(generatedAt: _t, dataDelay: '15 min'),
);
