import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/widgets.dart';
import '../../core/app_providers.dart';
import '../../shared/models/chart.dart';
import '../../shared/models/metric.dart';
import '../../shared/models/status.dart';
import '../../shared/models/alerts.dart';
import '../../shared/stores/alerts_store.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/routes.dart';

/// Step 1 deliverable: shows every UI-kit component with sample data.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String _range = '1Y';
  bool _offline = false;
  bool _stale = false;
  bool _loading = false;

  late final _asOf = DateTime.now().toUtc().subtract(const Duration(hours: 2));
  late final _points = List.generate(
    60,
    (i) => ChartPoint(
      DateTime.utc(2026, 1, 1).add(Duration(days: i * 6)),
      1500 + i * 4.0 + (i % 7) * 9 - (i % 3) * 14,
    ),
  );

  void _open(String symbol) => context.push(Routes.company(symbol));

  Metric _m(String display, MetricUnit u, double v, {String? basis}) => Metric(
        value: v, unit: u, display: display, basis: basis, source: 'NSE', asOf: _asOf);

  @override
  Widget build(BuildContext context) {
    final mock = context.watch<MockSettings>();
    final price = _m('₹1,742.30', MetricUnit.inr, 1742.3);
    return XScaffold(
      banner: Column(children: [
        if (_offline) const OfflineBanner(),
        if (_stale) StaleBanner(asOf: _asOf),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(XSpace.screenPad, XSpace.s16, XSpace.screenPad, XSpace.s32),
        children: [
          Row(children: [
            XIconButton(icon: LucideIcons.arrowLeft, semanticLabel: 'Back', onPressed: () => Navigator.of(context).maybePop()),
            const SizedBox(width: XSpace.s12),
            const Expanded(child: Text('Widget gallery', style: XText.h1)),
          ]),
          const SizedBox(height: XSpace.s4),
          const Text('Every Project X component, on sample data.', style: XText.body),
          const SizedBox(height: XSpace.s16),

          _section('Company screen (mock data)'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _toggle('Slow network (loading state)', mock.slow, (v) => mock.slow = v),
            _toggle('Network down (stale state)', mock.networkDown, (v) => mock.networkDown = v),
          ]),
          const SizedBox(height: XSpace.s12),
          XButton(label: 'Open INFY (data)', onPressed: () => _open('INFY')),
          const SizedBox(height: XSpace.s8),
          XButton(label: 'Open XYZ (empty: not found)', kind: XButtonKind.secondary, onPressed: () => _open('XYZ')),
          const SizedBox(height: XSpace.s8),
          XButton(label: 'Open BOOM (error + retry)', kind: XButtonKind.secondary, onPressed: () => _open('BOOM')),

          _section('Alerts (saved on this phone)'),
          const _AlertsDev(),

          _section('States'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _toggle('Offline banner', _offline, (v) => setState(() => _offline = v)),
            _toggle('Stale banner', _stale, (v) => setState(() => _stale = v)),
            _toggle('Skeleton', _loading, (v) => setState(() => _loading = v)),
          ]),

          _section('Typography'),
          XCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Text('₹1,742.30', style: XText.display),
            SizedBox(height: XSpace.s8),
            Text('Infosys Ltd', style: XText.h1),
            Text('Section title', style: XText.h2),
            Text('2.6%', style: XText.number),
            SizedBox(height: XSpace.s8),
            Text('Q3 profit beat what analysts expected.', style: XText.bodyL),
            Text('Builds software for big companies.', style: XText.body),
            Text('Profit grew 5 years in a row', style: XText.label),
            Text('NSE · Updated 3:45 PM', style: XText.caption),
            SizedBox(height: XSpace.s8),
            Text('WHY IT MOVED TODAY', style: XText.overline),
          ])),

          _section('Colors'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (n, c) in const [
              ('bg', XColors.bg), ('surface', XColors.surface), ('surface2', XColors.surface2),
              ('surface3', XColors.surface3), ('good', XColors.good), ('watch', XColors.watch),
              ('bad', XColors.bad), ('info', XColors.info), ('blue', XColors.accentBlue),
              ('purple', XColors.accentPurple), ('neutral', XColors.neutral),
            ])
              Column(children: [
                Container(
                  width: 56, height: 40,
                  decoration: BoxDecoration(
                    color: c, borderRadius: XRadius.smallR,
                    border: Border.all(color: XColors.surface3),
                  ),
                ),
                const SizedBox(height: XSpace.s4),
                Text(n, style: XText.caption),
              ]),
          ]),

          _section('Buttons'),
          XButton(label: 'Primary', onPressed: () {}),
          const SizedBox(height: XSpace.s8),
          XButton(label: 'Secondary', kind: XButtonKind.secondary, icon: LucideIcons.star, onPressed: () {}),
          const SizedBox(height: XSpace.s8),
          XButton(label: 'Ghost', kind: XButtonKind.ghost, onPressed: () {}),
          const SizedBox(height: XSpace.s8),
          XButton(label: 'Delete account', kind: XButtonKind.danger, onPressed: () {}),
          const SizedBox(height: XSpace.s8),
          XButton(label: 'Loading', loading: true, onPressed: () {}),
          const SizedBox(height: XSpace.s8),
          const XButton(label: 'Disabled', onPressed: null),
          const SizedBox(height: XSpace.s12),
          Row(children: [
            XIconButton(icon: LucideIcons.arrowLeft, semanticLabel: 'Back', onPressed: () {}),
            const SizedBox(width: XSpace.s8),
            XIconButton(icon: LucideIcons.bell, semanticLabel: 'Create alert', onPressed: () {}),
            const SizedBox(width: XSpace.s8),
            XIconButton(icon: LucideIcons.star, semanticLabel: 'Watchlist', color: XColors.watch, onPressed: () {}),
            const SizedBox(width: XSpace.s8),
            XIconButton(icon: LucideIcons.share2, semanticLabel: 'Share', onPressed: () {}),
          ]),

          _section('Search bar'),
          XSearchBar(onTap: () => XSnack.show(context, 'Would open full-screen search')),
          const SizedBox(height: XSpace.s8),
          const XSearchBar(hint: 'Editable field'),

          _section('Status'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in Status.values) StatusPill(status: s),
          ]),
          const SizedBox(height: XSpace.s12),
          Row(children: [
            for (final s in Status.values) ...[StatusIcon(status: s), const SizedBox(width: XSpace.s8)],
          ]),
          const SizedBox(height: XSpace.s12),
          const Wrap(spacing: 16, runSpacing: 8, children: [
            PriceChange(pct: 1.24),
            PriceChange(pct: -0.87),
            PriceChange(pct: 0),
            PriceChange(pct: null),
          ]),

          _section('Metric + source line'),
          XCard(
            child: XSkeleton(
              loading: _loading,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                MetricText(price, style: XText.display),
                const SizedBox(height: XSpace.s4),
                const PriceChange(pct: 1.24),
                const SizedBox(height: XSpace.s8),
                SourceLine(source: 'NSE', basis: 'Delayed 15 min', asOf: _asOf),
              ]),
            ),
          ),
          const SizedBox(height: XSpace.s8),
          XCard(child: MetricText(Metric(
            value: null, unit: MetricUnit.x, display: '—', source: 'NSE', asOf: _asOf))),

          _section('Chart'),
          XCard(
            padding: const EdgeInsets.fromLTRB(XSpace.s8, XSpace.s16, XSpace.s8, XSpace.s4),
            child: Column(children: [
              XLineChart(points: _points),
              RangePills(selected: _range, onChanged: (r) => setState(() => _range = r)),
            ]),
          ),

          _section('Health cards'),
          HealthGrid(children: [
            _health('Profit', Status.good, _m('₹26,000 Cr', MetricUnit.inrCr, 26000), 'Growing 5 years in a row',
                const SparkBars(values: [0.4, 0.5, 0.6, 0.8, 1.0])),
            _health('Debt', Status.good, _m('0.06x', MetricUnit.x, 0.06), 'Owes very little',
                const GaugeBar(value: 0.06)),
            _health('Valuation (PE)', Status.watch, _m('28.4x', MetricUnit.x, 28.4), 'Pricier than peers',
                const GaugeBar(value: 0.64, peerMark: 0.38, status: Status.watch, asDot: true)),
            _health('Dividends', Status.good, _m('2.6%', MetricUnit.pct, 2.6), 'Paid every year',
                const StreakDots(streak: [true, true, true, true, true])),
          ]),

          _section('Red flags'),
          XCard(child: Column(children: [
            for (final (t, s, d) in const [
              ('Promoter shares pledged', Status.good, '0%'),
              ('Auditor changed recently', Status.good, 'No'),
              ('Promoter holding', Status.watch, '−0.4% this qtr'),
              ('Debt rising fast', Status.bad, 'Yes'),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: XSpace.s6),
                child: Row(children: [
                  StatusIcon(status: s), const SizedBox(width: XSpace.s12),
                  Expanded(child: Text(t, style: XText.body.copyWith(color: XColors.text))),
                  Text(d, style: XText.label.copyWith(color: s.fg)),
                ]),
              ),
          ])),

          _section('Split bar'),
          const XCard(child: SplitBar(slices: [
            SplitSlice('US', 60), SplitSlice('Europe', 26), SplitSlice('Rest', 14),
          ])),

          _section('Section header'),
          SectionHeader(title: 'Your stocks today', actionLabel: 'See all', onAction: () {}),

          _section('Sheet, snackbar, info dot'),
          Row(children: [
            Expanded(child: XButton(
              label: 'Open sheet', kind: XButtonKind.secondary,
              onPressed: () => XBottomSheet.show(context, title: 'Debt', child: const Text(
                  'Debt to equity compares what the company owes with what it owns.',
                  style: XText.body)),
            )),
            const SizedBox(width: XSpace.s8),
            Expanded(child: XButton(
              label: 'Show snack', kind: XButtonKind.secondary,
              onPressed: () => XSnack.show(context, 'Removed INFY', onUndo: () {}),
            )),
            const InfoDot(term: 'PE ratio'),
          ]),

          _section('Empty and error'),
          const SizedBox(height: XSize.panelHeight, child: XCard(child: EmptyState(
              message: 'Star a stock to see it here', actionLabel: 'Search stocks', onAction: null))),
          const SizedBox(height: XSpace.s12),
          SizedBox(height: XSize.panelHeight, child: XCard(child: ErrorState(onRetry: () {}))),
        ],
      ),
    );
  }

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.only(top: XSpace.s32, bottom: XSpace.s12),
        child: Text(t.toUpperCase(), style: XText.overline.copyWith(color: XColors.textFaint)),
      );

  Widget _toggle(String label, bool on, ValueChanged<bool> f) => FilterChip(
        label: Text(label), selected: on, onSelected: f,
        showCheckmark: false,
        backgroundColor: XColors.surface2, selectedColor: XColors.accentBlue.withValues(alpha: 0.25),
        labelStyle: XText.caption.copyWith(color: on ? XColors.text : XColors.textMuted),
        side: BorderSide.none, shape: const StadiumBorder(),
      );

  Widget _health(String title, Status s, Metric m, String say, Widget visual) => HealthCardTile(
        title: title, status: s, metric: m, say: say, visual: visual,
        onTap: () => XBottomSheet.show(context, title: title, child: Text(say, style: XText.body)),
      );
}

/// Dev only: makes an alert "fire" so the History tab and the Home bell dot
/// can be tested without a backend.
class _AlertsDev extends StatelessWidget {
  const _AlertsDev();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AlertsStore>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        '${store.activeCount} active · ${store.history.length} in History · ${store.unread} unread',
        style: XText.label,
      ),
      const SizedBox(height: XSpace.s12),
      XButton(
        label: 'Simulate a fired alert',
        kind: XButtonKind.secondary,
        onPressed: () => _fire(context, store),
      ),
      const SizedBox(height: XSpace.s8),
      XButton(
        label: 'Clear all alerts',
        kind: XButtonKind.ghost,
        onPressed: store.clearAll,
      ),
    ]);
  }

  /// Fires the newest active alert; if there is none, makes a sample one first.
  void _fire(BuildContext context, AlertsStore store) {
    if (store.active.isEmpty) {
      store.create(symbol: 'INFY', name: 'Infosys Ltd', type: AlertType.priceAbove, value: 1900);
    }
    final a = store.active.first;
    store.fire(
      a.id,
      note: a.type == AlertType.redFlag ? 'Promoter holding fell this quarter.' : null,
    );
    XSnack.show(context, 'Fired: ${a.symbol}. Open the Alerts tab, then History.');
  }
}
