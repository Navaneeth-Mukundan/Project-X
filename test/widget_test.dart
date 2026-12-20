import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:project_x/app.dart';
import 'package:project_x/core/cache/cache_store.dart';
import 'package:project_x/core/app_providers.dart';
import 'package:project_x/core/realtime/socket_service.dart';
import 'package:project_x/core/licenses.dart';
import 'package:project_x/core/storage/prefs.dart';
import 'package:project_x/core/theme/colors.dart';
import 'package:project_x/core/utils/formatters.dart';
import 'package:project_x/core/widgets/widgets.dart';
import 'package:project_x/features/search/presentation/search_screen.dart';
import 'package:project_x/features/company/presentation/company_screen.dart';
import 'package:project_x/shared/models/company.dart';

Widget _app(Widget home, {CacheStore? cache, MockSettings? settings}) => AppProviders(
      cache: cache ?? InMemoryCacheStore(),
      prefs: InMemoryPrefs(),
      settings: settings,
      socket: MockSocketService(tickEvery: null),
      child: MaterialApp(home: home),
    );

/// The whole app (router + 4 tabs) on in-memory stores.
Widget _router({String at = '/home', CacheStore? cache, MockSettings? settings, PrefsStore? prefs}) => AppProviders(
      cache: cache ?? InMemoryCacheStore(),
      prefs: prefs ?? InMemoryPrefs(),
      settings: settings,
      socket: MockSocketService(tickEvery: null),
      child: ProjectXApp(initialLocation: at),
    );

void _phone(WidgetTester t, {double scale = 1}) {
  t.view.physicalSize = const Size(1080, 2400); // 360 x 800 logical
  t.view.devicePixelRatio = 3;
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
}

/// Prefs with these symbols already starred.
PrefsStore _starred(List<String> symbols) => InMemoryPrefs()..write('watchlist_symbols', jsonEncode(symbols));

/// Our screens have their own round back button (not the Material one).
Future<void> _back(WidgetTester t) => t.tap(find.byIcon(LucideIcons.arrowLeft).last);

/// Mock assets are read from disk (real I/O), so give the real event loop a
/// moment between fake-clock pumps.
Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await t.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  setUp(() {
    for (final f in ['INFY', 'home', 'companies']) {
      rootBundle.evict('docs/mock/$f.json');
    }
  });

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
    await t.pumpWidget(_router(at: '/gallery'));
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

  test('Inter and Space Grotesk OFL licenses are registered', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFontLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    final inter = entries.where((e) => e.packages.contains('Inter')).toList();
    final grotesk = entries.where((e) => e.packages.contains('Space Grotesk')).toList();
    expect(inter, hasLength(1));
    expect(grotesk, hasLength(1));
    expect(inter.first.paragraphs.map((p) => p.text).join(' '), contains('SIL OPEN FONT LICENSE'));
  });

  group('shell + home', () {
    testWidgets('4 tabs; home loads; tabs switch', (t) async {
      _phone(t);
      await t.pumpWidget(_router());
      await t.pump();
      for (final l in ['Home', 'Watchlist', 'Alerts', 'Profile']) {
        expect(find.text(l), findsWidgets);
      }
      await _settle(t);
      expect(find.textContaining('Good '), findsOneWidget);
      expect(find.text('Nifty 50'), findsOneWidget);
      expect(find.text('Your stocks today'), findsOneWidget);
      expect(find.textContaining('Delayed 15 min'), findsOneWidget);

      await t.tap(find.text('Watchlist'));
      await _settle(t);
      expect(find.text('Star a stock to see it here'), findsOneWidget); // empty watchlist
      await t.tap(find.text('Alerts'));
      await _settle(t);
      expect(find.text('0 of 20 alerts set'), findsOneWidget);
      await t.tap(find.text('Profile'));
      await _settle(t);
      expect(find.text('Notifications'), findsWidgets);
      expect(find.text('Log out'), findsOneWidget);
      await t.tap(find.text('Home'));
      await _settle(t);
      expect(find.text('Nifty 50'), findsOneWidget); // tab kept its state
      expect(t.takeException(), isNull);
    });

    testWidgets('home: no cache + network down → error with retry', (t) async {
      _phone(t);
      await t.pumpWidget(_router(settings: MockSettings()..networkDown = true));
      await _settle(t);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('home: cached + network down → stale bar', (t) async {
      _phone(t);
      final cache = InMemoryCacheStore();
      await t.pumpWidget(_router(cache: cache));
      await _settle(t);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(_router(cache: cache, settings: MockSettings()..networkDown = true));
      await _settle(t);
      expect(find.text('Nifty 50'), findsOneWidget);
      expect(find.textContaining('Last updated'), findsOneWidget);
    });

    testWidgets('home: tapping a stock opens the company on top of the tab bar', (t) async {
      _phone(t);
      await t.pumpWidget(_router(prefs: _starred(['INFY'])));
      await _settle(t);
      await t.tap(find.text('INFY').first);
      await _settle(t);
      expect(find.text('NSE · INFY'), findsOneWidget);
      expect(find.text('Watchlist'), findsNothing); // bottom nav is covered
      await _back(t);
      await _settle(t);
      expect(find.text('Your stocks today'), findsOneWidget);
    });

    testWidgets('home: "your stocks" rows = symbol, name, optional info-colored why line', (t) async {
      _phone(t);
      await t.pumpWidget(_router(prefs: _starred(['INFY'])));
      await _settle(t);
      // INFY has a why-moved line: name AND why are both shown, why in info color.
      expect(find.text('Infosys Ltd'), findsOneWidget);
      final why = t.widget<Text>(find.textContaining('Q3 profit beat expectations'));
      expect(why.style!.color, XColors.info);
      expect(why.maxLines, 1);
      expect(why.overflow, TextOverflow.ellipsis);
    });

    testWidgets('stock row: no why-moved text means name only', (t) async {
      _phone(t);
      await t.pumpWidget(const MaterialApp(
        home: Scaffold(body: StockRow(symbol: 'DEMP', name: 'Demo Pharma Ltd', price: null, changePct: null)),
      ));
      expect(find.text('Demo Pharma Ltd'), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is Text && w.style?.color == XColors.info), findsNothing);
    });

    testWidgets('home: most-searched chips are compact and show % change', (t) async {
      _phone(t);
      await t.pumpWidget(_router());
      await _settle(t);
      await t.scrollUntilVisible(find.text('Most searched today'), 300, scrollable: find.byType(Scrollable).first);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -250));
      await t.pump();
      Finder chip(String sym) =>
          find.byWidgetPredicate((w) => w is Semantics && w.properties.button == true && w.properties.label == sym);
      expect(t.getSize(chip('ACME')).width, lessThan(180)); // hugs content (full width would be 328)
      expect(t.getSize(chip('ACME')).height, greaterThanOrEqualTo(44));
      expect(find.text('▲ 1.80%'), findsOneWidget);
    });

    testWidgets('home greeting uses h2 (20)', (t) async {
      _phone(t);
      await t.pumpWidget(_router());
      await _settle(t);
      expect(t.widget<Text>(find.textContaining('Good ')).style!.fontSize, 20);
    });

    testWidgets('home at 2x text: no overflow', (t) async {
      _phone(t, scale: 2);
      await t.pumpWidget(_router());
      await _settle(t);
      for (var i = 0; i < 8; i++) {
        await t.drag(find.byType(Scrollable).first, const Offset(0, -400), warnIfMissed: false);
        await t.pump();
      }
      expect(t.takeException(), isNull);
    });
  });

  group('search', () {
    Future<void> type(WidgetTester t, String q) async {
      await t.enterText(find.byType(TextField), q);
      await t.pump(const Duration(milliseconds: 300)); // debounce
      await _settle(t);
    }

    testWidgets('opens from home, shows most searched before typing', (t) async {
      _phone(t);
      await t.pumpWidget(_router());
      await _settle(t);
      await t.tap(find.text('Search stocks, e.g. INFY'));
      await _settle(t);
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(find.text('Most searched today'), findsOneWidget);
    });

    testWidgets('min 2 chars, debounce, results, empty state', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/search'));
      await _settle(t);
      await t.enterText(find.byType(TextField), 'a');
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text('Most searched today'), findsOneWidget); // 1 char: still idle

      await type(t, 'acm');
      expect(find.text('Acme Software Ltd'), findsOneWidget);
      expect(find.text('Zorg Industries Ltd'), findsNothing);

      await type(t, 'xyzzy');
      expect(find.textContaining("No company found for 'xyzzy'"), findsOneWidget);
    });

    testWidgets('debounce: only the last query hits the API', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/search'));
      await _settle(t);
      await t.enterText(find.byType(TextField), 'ac');
      await t.pump(const Duration(milliseconds: 100));
      await t.enterText(find.byType(TextField), 'zorg');
      await t.pump(const Duration(milliseconds: 300));
      await _settle(t);
      expect(find.text('Zorg Industries Ltd'), findsOneWidget);
      expect(find.text('Acme Software Ltd'), findsNothing);
    });

    testWidgets('search → company → back keeps the query and results', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/search'));
      await _settle(t);
      await type(t, 'acm');
      await t.tap(find.text('Acme Software Ltd'));
      await _settle(t);
      expect(find.text('NSE · ACME'), findsOneWidget);
      expect(find.text('Acme Software Ltd'), findsWidgets);
      await _back(t);
      await _settle(t);
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(find.widgetWithText(TextField, 'acm'), findsOneWidget);
      expect(find.text('Acme Software Ltd'), findsOneWidget);
    });

    testWidgets('recent searches are saved after opening a result, and can be cleared', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/search'));
      await _settle(t);
      await type(t, 'zorg');
      await t.tap(find.text('Zorg Industries Ltd'));
      await _settle(t);
      await _back(t);
      await _settle(t);
      await t.enterText(find.byType(TextField), '');
      await t.pump(const Duration(milliseconds: 300));
      await _settle(t);
      expect(find.text('Recent searches'), findsOneWidget);
      expect(find.text('zorg'), findsOneWidget);
      await t.tap(find.text('Clear all'));
      await t.pump();
      expect(find.text('Recent searches'), findsNothing);
    });

    testWidgets('star toggle in results', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/search'));
      await _settle(t);
      await type(t, 'infy');
      await t.tap(find.bySemanticsLabel('Add INFY to watchlist'));
      await t.pump();
      expect(find.bySemanticsLabel('Remove INFY from watchlist'), findsOneWidget);
    });

    testWidgets('network down, no cache → error with retry', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/search', settings: MockSettings()..networkDown = true));
      await _settle(t);
      await type(t, 'acm');
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('recently viewed appears on Home after opening a company', (t) async {
      _phone(t);
      await t.pumpWidget(_router());
      await _settle(t);
      await t.tap(find.text('Search stocks, e.g. INFY'));
      await _settle(t);
      await type(t, 'lorem');
      await t.tap(find.text('Lorem Telecom Ltd'));
      await _settle(t);
      await _back(t);
      await _settle(t);
      await _back(t);
      await _settle(t);
      await t.scrollUntilVisible(find.text('Recently viewed'), 300, scrollable: find.byType(Scrollable).first);
      expect(find.text('Recently viewed'), findsOneWidget);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -200));
      await t.pump();
      expect(find.text('LORM'), findsOneWidget);
    });
  });
}
