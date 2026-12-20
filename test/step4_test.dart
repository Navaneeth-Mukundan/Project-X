import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:project_x/app.dart';
import 'package:project_x/core/app_providers.dart';
import 'package:project_x/core/realtime/socket_service.dart';
import 'package:project_x/core/cache/cache_store.dart';
import 'package:project_x/core/cache/cached_fetcher.dart';
import 'package:project_x/core/network/mock_api_client.dart';
import 'package:project_x/features/company/data/company_repository.dart';
import 'package:project_x/core/storage/prefs.dart';
import 'package:project_x/core/widgets/widgets.dart';
import 'package:project_x/features/watchlist/data/watchlist_repository.dart';
import 'package:project_x/features/watchlist/presentation/watchlist_controller.dart';
import 'package:project_x/features/watchlist/presentation/watchlist_feed.dart';
import 'package:project_x/shared/models/alerts.dart';
import 'package:project_x/shared/models/home.dart';
import 'package:project_x/shared/models/metric.dart';
import 'package:project_x/shared/stores/alerts_store.dart';
import 'package:project_x/shared/stores/watchlist_store.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

Widget _router({String at = '/home', CacheStore? cache, MockSettings? settings, PrefsStore? prefs}) => AppProviders(
      cache: cache ?? InMemoryCacheStore(),
      prefs: prefs ?? InMemoryPrefs(),
      settings: settings,
      socket: MockSocketService(tickEvery: null),
      child: ProjectXApp(initialLocation: at),
    );

PrefsStore _starred(List<String> symbols) => InMemoryPrefs()..write('watchlist_symbols', jsonEncode(symbols));

void _phone(WidgetTester t, {double scale = 1}) {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 3;
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
}

/// Mock assets are read from disk (real I/O): give the real event loop time
/// between fake-clock pumps, and keep going while a skeleton is still showing.
Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 16; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await t.pump(const Duration(milliseconds: 400));
    final loading = t.widgetList<Skeletonizer>(find.byType(Skeletonizer)).any((s) => s.enabled);
    if (i >= 3 && !loading) break;
  }
}

Future<void> _back(WidgetTester t) => t.tap(find.byIcon(LucideIcons.arrowLeft).last);

/// A store or service from the running app.
S _read<S>(WidgetTester t) => Provider.of<S>(t.element(find.byType(Scaffold).first), listen: false);

Metric _m(double v, {String? display}) => Metric(
      value: v, unit: MetricUnit.pct, display: display ?? '$v%', source: 'NSE', asOf: DateTime.utc(2026, 1, 1));

WatchQuote _quote(String sym, double pct) => WatchQuote(
      item: WatchItem(symbol: sym, name: '$sym Ltd', price: _m(100), changePct: _m(pct)),
      flags: const [],
      fetchedAt: DateTime.utc(2026, 1, 1),
    );

/// Never called: these controller tests put quotes in by hand.
final _unusedCompanies = CompanyRepository(CachedFetcher(MockApiClient(), InMemoryCacheStore()));

/// The sheet's own Create button (the Alerts tab has one too, behind it).
Finder get _sheetCreate =>
    find.descendant(of: find.byType(XBottomSheet), matching: find.widgetWithText(XButton, 'Create alert'));

/// Home's bell button, found by its accessibility label.
Finder _bell(String label) => find.byWidgetPredicate((w) => w is XIconButton && w.semanticLabel == label);

double _y(WidgetTester t, String text) => t.getTopLeft(find.text(text)).dy;

void main() {
  setUp(() {
    // Also the per-symbol files that do not exist: a failed asset load is cached
    // too, and a cached load from an earlier test's fake clock never completes.
    for (final f in ['INFY', 'home', 'companies', 'ACME', 'ZORG', 'BLUB', 'SMPS', 'DEMP', 'TSTM', 'EXMP', 'MOCK', 'PLCH', 'LORM']) {
      rootBundle.evict('docs/mock/$f.json');
    }
  });

  group('WatchlistStore', () {
    test('toggle, remove with index, undo, move, and it survives a restart', () async {
      final prefs = InMemoryPrefs();
      final s = WatchlistStore(prefs);
      expect(s.toggle('infy'), isTrue);
      s.toggle('TCS');
      s.toggle('ACME');
      expect(s.symbols, ['INFY', 'TCS', 'ACME']);
      expect(s.remove('TCS'), 1);
      expect(s.remove('NOPE'), isNull);
      s.insertAt('TCS', 1);
      expect(s.symbols, ['INFY', 'TCS', 'ACME']);
      s.move(2, 0);
      expect(s.symbols, ['ACME', 'INFY', 'TCS']);
      expect(s.toggle('INFY'), isFalse);

      final again = WatchlistStore(prefs);
      await again.load();
      expect(again.symbols, ['ACME', 'TCS']);
    });
  });

  group('AlertsStore', () {
    test('create, duplicate, toggle, delete + undo', () {
      final s = AlertsStore(InMemoryPrefs());
      expect(s.create(symbol: 'infy', type: AlertType.priceAbove, value: 1900), CreateAlertResult.created);
      expect(s.create(symbol: 'INFY', type: AlertType.priceAbove, value: 1900), CreateAlertResult.duplicate);
      expect(s.create(symbol: 'INFY', type: AlertType.priceAbove, value: 2000), CreateAlertResult.created);
      expect(s.activeCount, 2);
      final id = s.active.first.id;
      s.setActive(id, false);
      expect(s.active.firstWhere((a) => a.id == id).active, isFalse);
      final gone = s.remove(id)!;
      expect(s.activeCount, 1);
      expect(s.restore(gone), isTrue);
      expect(s.activeCount, 2);
    });

    test('limit is 20, and undo cannot go past it', () {
      final s = AlertsStore(InMemoryPrefs());
      for (var i = 0; i < 20; i++) {
        expect(s.create(symbol: 'S$i', type: AlertType.results), CreateAlertResult.created);
      }
      expect(s.isFull, isTrue);
      expect(s.create(symbol: 'EXTRA', type: AlertType.results), CreateAlertResult.limitReached);
      final gone = s.remove(s.active.first.id)!;
      expect(s.create(symbol: 'EXTRA', type: AlertType.results), CreateAlertResult.created);
      expect(s.restore(gone), isFalse);
      expect(s.activeCount, 20);
    });

    test('fire moves an alert to History and counts as unread until seen', () {
      final s = AlertsStore(InMemoryPrefs());
      s.create(symbol: 'INFY', type: AlertType.priceAbove, value: 1900);
      s.fire(s.active.first.id);
      expect(s.activeCount, 0);
      expect(s.history, hasLength(1));
      expect(s.unread, 1);
      s.markHistorySeen();
      expect(s.unread, 0);
      expect(s.isFull, isFalse); // fired alerts free their slot
    });

    test('saved on the phone; one corrupt entry does not lose the rest', () async {
      final prefs = InMemoryPrefs();
      final s = AlertsStore(prefs);
      s.create(symbol: 'INFY', type: AlertType.redFlag);
      s.create(symbol: 'TCS', type: AlertType.priceBelow, value: 3000);
      s.fire(s.active.last.id);
      final saved = jsonDecode((await prefs.read('alerts'))!) as List;
      await prefs.write('alerts', jsonEncode([...saved, {'id': 'bad', 'type': 'nonsense'}]));

      final again = AlertsStore(prefs);
      await again.load();
      expect(again.activeCount, 1);
      expect(again.history, hasLength(1));
      expect(again.delayNoteSeen, isTrue);
    });
  });

  group('WatchlistController', () {
    test('sorts: my order, biggest move (up or down), A–Z', () {
      final store = WatchlistStore(InMemoryPrefs())..toggle('TCS')..toggle('ACME')..toggle('INFY')..toggle('NODATA');
      final feed = WatchlistFeed(WatchlistRepository(_unusedCompanies), store);
      feed.quotes
        ..['TCS'] = _quote('TCS', 0.4)
        ..['ACME'] = _quote('ACME', -2.5)
        ..['INFY'] = _quote('INFY', 1.2);
      final c = WatchlistController(feed, store);
      expect(c.symbols, ['TCS', 'ACME', 'INFY', 'NODATA']);
      c.setSort(WatchSort.move);
      expect(c.symbols, ['ACME', 'INFY', 'TCS', 'NODATA']); // -2.5 beats +1.2; no numbers last
      c.setSort(WatchSort.name);
      expect(c.symbols, ['ACME', 'INFY', 'NODATA', 'TCS']);
      c.reorder(0, 2); // ignored: not in My order
      expect(store.symbols, ['TCS', 'ACME', 'INFY', 'NODATA']);
      c.setSort(WatchSort.mine);
      c.reorder(0, 3); // Flutter's convention: new index is one past the end spot
      expect(store.symbols, ['ACME', 'INFY', 'TCS', 'NODATA']);
      c.dispose();
    });
  });

  group('Watchlist screen', () {
    testWidgets('empty: one line + Search stocks', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/watchlist'));
      await _settle(t);
      expect(find.text('Star a stock to see it here'), findsOneWidget);
      await t.tap(find.text('Search stocks').last);
      await _settle(t);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('rows, red-flag badge, and the 3 sorts', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/watchlist', prefs: _starred(['TSTM', 'ACME', 'INFY'])));
      await _settle(t);
      expect(find.text('3 stocks'), findsOneWidget);
      expect(find.text('1 flag'), findsNWidgets(3)); // every sample company has one flag to watch
      expect(find.text('₹1,842.60'), findsNWidgets(3));
      expect(_y(t, 'TSTM'), lessThan(_y(t, 'ACME')));
      expect(find.byIcon(LucideIcons.gripVertical), findsNWidgets(3));

      await t.tap(find.text('A–Z'));
      await _settle(t);
      expect(_y(t, 'ACME'), lessThan(_y(t, 'INFY')));
      expect(_y(t, 'INFY'), lessThan(_y(t, 'TSTM')));
      expect(find.byIcon(LucideIcons.gripVertical), findsNothing); // no reordering outside My order

      await t.tap(find.text('Biggest move'));
      await _settle(t);
      expect(find.text('TSTM'), findsOneWidget);
      await t.tap(find.text('My order'));
      await _settle(t);
      expect(_y(t, 'TSTM'), lessThan(_y(t, 'ACME')));
      expect(t.takeException(), isNull);
    });

    testWidgets('drag the handle to reorder, and the order is saved', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/watchlist', prefs: _starred(['TSTM', 'ACME', 'INFY'])));
      await _settle(t);
      final g = await t.startGesture(t.getCenter(find.byIcon(LucideIcons.gripVertical).first));
      await t.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 12; i++) {
        await g.moveBy(const Offset(0, 10));
        await t.pump(const Duration(milliseconds: 50));
      }
      await g.up();
      await _settle(t); // the list reports the new order after the drop animation
      expect(_read<WatchlistStore>(t).symbols, ['ACME', 'TSTM', 'INFY']);
      expect(_y(t, 'ACME'), lessThan(_y(t, 'TSTM')));
    });

    testWidgets('swipe to remove, Undo puts it back in the same place', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/watchlist', prefs: _starred(['TSTM', 'ACME', 'INFY'])));
      await _settle(t);
      await t.drag(find.text('ACME'), const Offset(-700, 0));
      await _settle(t);
      expect(find.text('Removed ACME'), findsOneWidget);
      expect(find.text('ACME'), findsNothing);
      expect(_read<WatchlistStore>(t).symbols, ['TSTM', 'INFY']);

      await t.tap(find.text('Undo'));
      await _settle(t);
      expect(_read<WatchlistStore>(t).symbols, ['TSTM', 'ACME', 'INFY']);
      expect(find.text('ACME'), findsOneWidget);
    });

    testWidgets('removing the last stock shows the empty state', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/watchlist', prefs: _starred(['INFY'])));
      await _settle(t);
      await t.drag(find.text('INFY'), const Offset(-700, 0));
      await _settle(t);
      expect(find.text('Star a stock to see it here'), findsOneWidget);
    });

    testWidgets('tap a row → company on top of the nav bar', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/watchlist', prefs: _starred(['INFY'])));
      await _settle(t);
      await t.tap(find.text('Infosys Ltd'));
      await _settle(t);
      expect(find.text('NSE · INFY'), findsOneWidget);
      await _back(t);
      await _settle(t);
      expect(find.text('Watchlist'), findsWidgets);
    });

    testWidgets('network down, nothing cached → error with Try again', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/watchlist', prefs: _starred(['INFY']), settings: MockSettings()..networkDown = true));
      await _settle(t);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('network down, cached → last numbers with the amber bar', (t) async {
      _phone(t);
      final cache = InMemoryCacheStore();
      final prefs = _starred(['INFY']);
      await t.pumpWidget(_router(at: '/watchlist', cache: cache, prefs: prefs));
      await _settle(t);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(_router(at: '/watchlist', cache: cache, prefs: prefs, settings: MockSettings()..networkDown = true));
      await _settle(t);
      expect(find.text('₹1,842.60'), findsOneWidget);
      expect(find.textContaining('Last updated'), findsOneWidget);
    });

    testWidgets('2x text: no overflow', (t) async {
      _phone(t, scale: 2);
      await t.pumpWidget(_router(at: '/watchlist', prefs: _starred(['TSTM', 'ACME', 'INFY'])));
      await _settle(t);
      expect(t.takeException(), isNull);
    });
  });

  group('Home reads the local watchlist', () {
    testWidgets('nothing starred → empty state, none of the old mock stocks', (t) async {
      _phone(t);
      await t.pumpWidget(_router());
      await _settle(t);
      expect(find.text('Star a stock to see it here'), findsOneWidget);
      expect(find.text('Infosys Ltd'), findsNothing);
      expect(find.text('Red flags in your watchlist'), findsNothing);
    });

    testWidgets('starring a stock makes it appear, with its red flag', (t) async {
      _phone(t);
      await t.pumpWidget(_router());
      await _settle(t);
      _read<WatchlistStore>(t).toggle('INFY');
      await _settle(t);
      expect(find.text('Infosys Ltd'), findsOneWidget);
      expect(find.text('Red flags in your watchlist'), findsOneWidget);
      expect(find.text('Promoter holding'), findsOneWidget);
      _read<WatchlistStore>(t).toggle('INFY');
      await _settle(t);
      expect(find.text('Infosys Ltd'), findsNothing);
      expect(find.text('Red flags in your watchlist'), findsNothing);
    });

    testWidgets('shows at most 5, and See all opens the Watchlist tab', (t) async {
      _phone(t);
      t.view.physicalSize = const Size(1080, 6000); // tall, so every built row is on screen
      await t.pumpWidget(_router(prefs: _starred(['ACME', 'ZORG', 'BLUB', 'SMPS', 'DEMP', 'TSTM', 'EXMP'])));
      await _settle(t);
      expect(find.byType(StockRow), findsNWidgets(5));
      await t.tap(find.text('See all'));
      await _settle(t);
      expect(find.text('7 stocks'), findsOneWidget);
    });
  });

  group('Alerts screen', () {
    testWidgets('empty Active and History, delay note shown once', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/alerts'));
      await _settle(t);
      expect(find.text('0 of 20 alerts set'), findsOneWidget);
      expect(find.textContaining('No alerts yet'), findsOneWidget);
      expect(find.textContaining('delayed 15 min'), findsOneWidget);
      await t.tap(find.text('Got it'));
      await _settle(t);
      expect(find.textContaining('delayed 15 min'), findsNothing);
      await t.tap(find.text('History'));
      await _settle(t);
      expect(find.textContaining('Nothing has fired yet'), findsOneWidget);
    });

    testWidgets('create from the tab: pick a stock, price alert, row appears', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/alerts'));
      await _settle(t);
      await t.tap(find.byIcon(LucideIcons.plus));
      await _settle(t);
      expect(find.text('STOCK'), findsOneWidget);
      expect(find.textContaining('delayed 15 min'), findsNWidgets(2)); // card + sheet note

      await t.enterText(find.byType(TextField), 'inf');
      await t.pump(const Duration(milliseconds: 300));
      await _settle(t);
      await t.tap(find.text('Infosys Ltd').last);
      await _settle(t);
      expect(find.text('ALERT ME WHEN'), findsOneWidget);
      for (final l in ['Price goes above', 'Price goes below', 'Any new red flag', 'Quarterly results are out']) {
        expect(find.text(l), findsOneWidget);
      }
      expect(find.textContaining('Now ₹1,842.60'), findsNothing); // shown as parts, below
      expect(find.text('₹1,842.60'), findsOneWidget);

      final create = _sheetCreate;
      expect(t.widget<XButton>(create).onPressed, isNull); // no price yet
      await t.enterText(find.byType(TextField), '1,900');
      await t.pump();
      await t.ensureVisible(create);
      await t.tap(create);
      await _settle(t);

      expect(find.text('Alert set: INFY above ₹1,900'), findsOneWidget);
      expect(find.text('Price goes above ₹1,900'), findsOneWidget);
      expect(find.text('1 of 20 alerts set'), findsOneWidget);
      expect(find.textContaining('delayed 15 min'), findsNothing); // explained once
    });

    testWidgets('create from the Company bell: stock is fixed, all 4 types', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/company/INFY'));
      await _settle(t);
      await t.tap(find.byIcon(LucideIcons.bell));
      await _settle(t);
      expect(find.text('Create alert'), findsNWidgets(2)); // title + button
      expect(find.text('Change'), findsNothing); // fixed stock
      expect(find.byType(TextField), findsOneWidget); // price field only, no search

      final create = _sheetCreate;
      await t.enterText(find.byType(TextField), '1000');
      await t.pump();
      expect(find.textContaining("Today's price is ₹1,842.60"), findsOneWidget);
      expect(t.widget<XButton>(create).onPressed, isNull);

      await t.tap(find.text('Price goes below'));
      await t.pump();
      expect(find.textContaining("Today's price"), findsNothing); // 1,000 is below today's price
      expect(t.widget<XButton>(create).onPressed, isNotNull);

      await t.tap(find.text('Any new red flag'));
      await t.pump();
      expect(find.byType(TextField), findsNothing);
      await t.ensureVisible(create);
      await t.tap(create);
      await _settle(t);
      expect(find.text('Alert set: INFY new red flags'), findsOneWidget);
      final a = _read<AlertsStore>(t).active.single;
      expect((a.symbol, a.type, a.value), ('INFY', AlertType.redFlag, null));
    });

    testWidgets('20 alert limit: message and disabled button', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/alerts'));
      await _settle(t);
      final store = _read<AlertsStore>(t);
      for (var i = 0; i < 20; i++) {
        store.create(symbol: 'S$i', type: AlertType.results);
      }
      await _settle(t);
      expect(find.text('20 of 20 alerts set'), findsOneWidget);
      await t.tap(find.byIcon(LucideIcons.plus));
      await _settle(t);
      expect(find.textContaining('the most we allow'), findsOneWidget);
      expect(t.widget<XButton>(_sheetCreate).onPressed, isNull);
    });

    testWidgets('on/off toggle', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/alerts'));
      await _settle(t);
      final store = _read<AlertsStore>(t)..create(symbol: 'INFY', type: AlertType.priceBelow, value: 1500.5);
      await _settle(t);
      expect(find.text('Price goes below ₹1,500.50'), findsOneWidget);
      expect(t.widget<Switch>(find.byType(Switch)).value, isTrue);
      await t.tap(find.byType(Switch));
      await _settle(t);
      expect(store.active.single.active, isFalse);
      expect(t.widget<Switch>(find.byType(Switch)).value, isFalse);
    });

    testWidgets('swipe to delete, Undo restores it', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/alerts'));
      await _settle(t);
      final store = _read<AlertsStore>(t)..create(symbol: 'INFY', type: AlertType.results);
      await _settle(t);
      await t.drag(find.text('Quarterly results are out'), const Offset(-700, 0));
      await _settle(t);
      expect(store.activeCount, 0);
      expect(find.text('Deleted alert for INFY'), findsOneWidget);
      await t.tap(find.text('Undo'));
      await _settle(t);
      expect(store.activeCount, 1);
      expect(find.text('Quarterly results are out'), findsOneWidget);
    });

    testWidgets('tap an alert → its company', (t) async {
      _phone(t);
      await t.pumpWidget(_router(at: '/alerts'));
      await _settle(t);
      _read<AlertsStore>(t).create(symbol: 'INFY', type: AlertType.results);
      await _settle(t);
      await t.tap(find.text('Quarterly results are out'));
      await _settle(t);
      expect(find.text('NSE · INFY'), findsOneWidget);
    });

    testWidgets('dev gallery fires an alert → History, and Home bell dot clears when seen', (t) async {
      _phone(t);
      await t.pumpWidget(_router());
      await _settle(t);
      expect(_bell('Alerts'), findsOneWidget); // no dot yet

      await t.tap(find.text('Profile'));
      await _settle(t);
      await t.tap(find.text('About'));
      await _settle(t);
      await t.tap(find.text('Widget gallery'));
      await _settle(t);
      final fire = find.text('Simulate a fired alert');
      await t.scrollUntilVisible(fire, 300, scrollable: find.byType(Scrollable).first);
      await t.tap(fire);
      await _settle(t);
      expect(_read<AlertsStore>(t).history, hasLength(1));
      Navigator.of(t.element(find.byType(Scaffold).last)).pop(); // the gallery's back button is scrolled away
      await t.pump();
      await _settle(t);

      await t.tap(find.text('Home'));
      await _settle(t);
      expect(_bell('Alerts, 1 unread'), findsOneWidget);

      await t.tap(find.text('Alerts').last);
      await _settle(t);
      await t.tap(find.text('History'));
      await _settle(t);
      expect(find.text('INFY went above ₹1,900'), findsOneWidget);
      expect(_read<AlertsStore>(t).unread, 0);

      await t.tap(find.text('Home'));
      await _settle(t);
      expect(_bell('Alerts'), findsOneWidget);
    });

    testWidgets('2x text: Alerts tab and the create sheet do not overflow', (t) async {
      _phone(t, scale: 2);
      await t.pumpWidget(_router(at: '/alerts'));
      await _settle(t);
      final store = _read<AlertsStore>(t)
        ..create(symbol: 'INFY', name: 'Infosys Ltd', type: AlertType.priceAbove, value: 1900)
        ..create(symbol: 'TCS', type: AlertType.redFlag);
      store.fire(store.active.first.id, note: 'Promoter holding fell this quarter.');
      await _settle(t);
      await t.tap(find.text('History'));
      await _settle(t);
      await t.tap(find.text('Active'));
      await _settle(t);
      await t.tap(find.byIcon(LucideIcons.plus));
      await _settle(t);
      expect(t.takeException(), isNull);
    });
  });
}
