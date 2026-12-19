import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/app.dart';
import 'package:project_x/core/cache/cache_store.dart';
import 'package:project_x/core/app_providers.dart';
import 'package:project_x/core/utils/formatters.dart';
import 'package:project_x/core/widgets/widgets.dart';
import 'package:project_x/features/company/presentation/company_screen.dart';
import 'package:project_x/shared/models/company.dart';

Widget _app(Widget home, {CacheStore? cache, MockSettings? settings}) => AppProviders(
      cache: cache ?? InMemoryCacheStore(),
      settings: settings,
      child: MaterialApp(home: home),
    );

void _phone(WidgetTester t, {double scale = 1}) {
  t.view.physicalSize = const Size(1080, 2400); // 360 x 800 logical
  t.view.devicePixelRatio = 3;
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
}

/// Mock assets are read from disk (real I/O), so give the real event loop a
/// moment between fake-clock pumps.
Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await t.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  setUp(() => rootBundle.evict('docs/mock/INFY.json'));

  test('formatters', () {
    expect(formatInr(1234567.5), '₹12,34,567.50');
    expect(formatPct(-0.5), '−0.50%');
    expect(formatTimeIst(DateTime.utc(2026, 12, 19, 10, 15)), '3:45 PM');
  });

  group('models', () {
    final json = jsonDecode(File('docs/mock/INFY.json').readAsStringSync()) as Map<String, dynamic>;

    test('INFY mock parses into typed health cards', () {
      final c = Company.fromJson(json);
      expect(c.symbol, 'INFY');
      expect(c.health.map((h) => h.runtimeType.toString()),
          ['ProfitCard', 'DebtCard', 'ValuationCard', 'DividendsCard']);
      expect((c.health[2] as ValuationCard).peerMark, 0.38);
      expect(c.quote.price.display, '₹1,842.60');
    });

    test('unknown health key and null whyMoved do not crash', () {
      final j = jsonDecode(jsonEncode(json)) as Map<String, dynamic>;
      (j['health'] as List).add({
        'key': 'newThing', 'title': 'New', 'status': 'mystery', 'say': 'x',
        'metric': {'value': null, 'unit': 'weird', 'asOf': '2026-12-19T10:15:00Z'},
      });
      j['whyMoved'] = null;
      final c = Company.fromJson(j);
      expect(c.health.last, isA<UnknownCard>());
      expect(c.health.last.status.name, 'neutral');
      expect(c.health.last.metric.value, isNull);
      expect(c.whyMoved, isNull);
    });
  });

  testWidgets('gallery renders every section', (t) async {
    _phone(t);
    await t.pumpWidget(AppProviders(cache: InMemoryCacheStore(), child: const ProjectXApp()));
    expect(find.text('Widget gallery'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Try again'), 600, scrollable: find.byType(Scrollable).first);
    expect(t.takeException(), isNull);
  });

  group('company screen', () {
    testWidgets('loading → data', (t) async {
      _phone(t);
      await t.pumpWidget(_app(const CompanyScreen(symbol: 'INFY')));
      await t.pump(); // first frame: skeleton, no data yet
      expect(find.text('Infosys Ltd'), findsNothing);
      await _settle(t);
      expect(find.text('Infosys Ltd'), findsOneWidget);
      expect(find.text('₹1,842.60'), findsOneWidget);
      expect(find.text('NSE · INFY'), findsOneWidget);
      expect(find.text('WHY IT MOVED TODAY'), findsOneWidget);
      await t.scrollUntilVisible(find.text('Health at a glance'), 300,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Health at a glance'), findsOneWidget);
      expect(find.textContaining('Last updated'), findsNothing);
      expect(t.takeException(), isNull);
    });

    testWidgets('empty: unknown symbol', (t) async {
      _phone(t);
      await t.pumpWidget(_app(const CompanyScreen(symbol: 'XYZ')));
      await _settle(t);
      expect(find.textContaining("No company found for 'XYZ'"), findsOneWidget);
    });

    testWidgets('error: server failure shows retry, never a blank', (t) async {
      _phone(t);
      await t.pumpWidget(_app(const CompanyScreen(symbol: 'BOOM')));
      await _settle(t);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('stale: network down with cache shows last data + amber bar', (t) async {
      _phone(t);
      final cache = InMemoryCacheStore();
      // 1) prime the cache while online
      await t.pumpWidget(_app(const CompanyScreen(symbol: 'INFY'), cache: cache));
      await _settle(t);
      expect(find.text('Infosys Ltd'), findsOneWidget);
      // 2) fresh app, network down: cached copy still renders
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(_app(const CompanyScreen(symbol: 'INFY'),
          cache: cache, settings: MockSettings()..networkDown = true));
      await _settle(t);
      expect(find.text('Infosys Ltd'), findsOneWidget);
      expect(find.textContaining('Last updated'), findsOneWidget);
    });

    testWidgets('red flag and health sheets open', (t) async {
      _phone(t);
      await t.pumpWidget(_app(const CompanyScreen(symbol: 'INFY')));
      await _settle(t);
      await t.scrollUntilVisible(find.text('Promoter holding'), 300, scrollable: find.byType(Scrollable).first);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -250));
      await t.pump();
      await t.tap(find.text('Promoter holding'));
      await t.pumpAndSettle();
      expect(find.text('Why it matters'.toUpperCase()), findsOneWidget);
    });

    testWidgets('chart range switch reloads and keeps the chart', (t) async {
      _phone(t);
      await t.pumpWidget(_app(const CompanyScreen(symbol: 'INFY')));
      await _settle(t);
      expect(find.byType(XLineChart), findsOneWidget);
      await t.tap(find.text('1M'));
      await t.pump(); // new range is loading: no stale chart under the wrong pill
      expect(find.byType(XLineChart), findsNothing);
      await _settle(t);
      expect(find.byType(XLineChart), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('no overflow at 2x text size', (t) async {
      _phone(t, scale: 2);
      await t.pumpWidget(_app(const CompanyScreen(symbol: 'INFY')));
      await _settle(t);
      await t.scrollUntilVisible(find.textContaining('not investment advice'), 300,
          scrollable: find.byType(Scrollable).first);
      expect(t.takeException(), isNull);
    });
  });
}
