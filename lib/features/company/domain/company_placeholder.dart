import '../../../shared/models/company.dart';
import '../../../shared/models/metric.dart';
import '../../../shared/models/status.dart';

/// Fake content with realistic text lengths: Skeletonizer turns it into the
/// loading shimmer so the skeleton matches the real layout exactly.
final _t = DateTime.utc(2026, 1, 1);
Metric _m(String d, MetricUnit u) => Metric(value: 1, unit: u, display: d, source: 'NSE', asOf: _t);

final Company companyPlaceholder = Company(
  symbol: 'XXXXX',
  name: 'Company name placeholder',
  sector: 'Sector name',
  capSize: 'large',
  quote: Quote(
    price: _m('₹0,000.00', MetricUnit.inr),
    change: _m('+₹00.00', MetricUnit.inr),
    changePct: _m('+0.00%', MetricUnit.pct),
  ),
  whyMoved: WhyMoved(
    say: 'A short sentence about what moved this stock today, written in plain words.',
    source: 'NSE filing',
    asOf: _t,
  ),
  health: [
    for (final k in const ['Profit', 'Debt', 'Valuation (PE)', 'Dividends'])
      HealthCard.unknown(
        id: k, title: k, status: Status.neutral,
        say: 'Short plain line here', metric: _m('₹00,000 Cr', MetricUnit.inrCr),
      ),
  ],
  redFlags: const RedFlags(summary: '1 to watch', items: [
    RedFlag(key: 'a', title: 'Promoter shares pledged', status: Status.neutral, display: '0%'),
    RedFlag(key: 'b', title: 'Auditor changed recently', status: Status.neutral, display: 'No'),
    RedFlag(key: 'c', title: 'Debt rising fast', status: Status.neutral, display: 'No'),
    RedFlag(key: 'd', title: 'Promoter holding', status: Status.neutral, display: '0.0% this qtr'),
  ]),
  about: const About(
    say: 'Builds and runs software and tech systems for big companies, mostly abroad.',
    revenueSplit: [RevenueSlice(label: 'US', pct: 60), RevenueSlice(label: 'EU', pct: 40)],
  ),
  meta: Meta(generatedAt: _t, dataDelay: '15 min'),
);
