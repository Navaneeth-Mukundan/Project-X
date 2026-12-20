import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/app.dart';
import 'package:project_x/core/app_providers.dart';
import 'package:project_x/core/cache/cache_store.dart';
import 'package:project_x/core/realtime/socket_service.dart';
import 'package:project_x/core/storage/prefs.dart';
import 'package:skeletonizer/skeletonizer.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 16; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await t.pump(const Duration(milliseconds: 400));
    final loading = t.widgetList<Skeletonizer>(find.byType(Skeletonizer)).any((s) => s.enabled);
    if (i >= 3 && !loading) break;
  }
}

void _phone(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

Widget _app(String at, MockSocketService socket, {PrefsStore? prefs}) => AppProviders(
      cache: InMemoryCacheStore(),
      prefs: prefs ?? InMemoryPrefs(),
      socket: socket,
      child: ProjectXApp(initialLocation: at),
    );

void main() {
  setUp(() {
    for (final f in ['INFY', 'home', 'companies', 'ACME', 'ZORG', 'BLUB', 'SMPS', 'DEMP', 'TSTM', 'EXMP', 'MOCK', 'PLCH', 'LORM']) {
      rootBundle.evict('docs/mock/$f.json');
    }
  });

  group('MockSocketService', () {
    test('rooms are counted: the last leave is the real one', () async {
      final s = MockSocketService(tickEvery: null);
      await s.connect();
      s.join('infy', lastPrice: 100);
      s.join('INFY');
      s.leave('INFY');
      s.emit('INFY', 101, 100);
      final got = <QuoteUpdate>[];
      s.quotes.listen(got.add);
      s.emit('INFY', 102, 101);
      await Future<void>.delayed(Duration.zero);
      expect(got.single.symbol, 'INFY');
      expect(got.single.quote.price.display, '₹102.00');
      expect(got.single.quote.changePct.display, '+0.99%');
      expect(got.single.quote.price.source, isNotEmpty);
      s.dispose();
    });

    test('ticks on a timer only while connected', () async {
      final s = MockSocketService(tickEvery: const Duration(milliseconds: 20));
      final got = <QuoteUpdate>[];
      s.quotes.listen(got.add);
      s.join('TCS', lastPrice: 4000);
      await Future<void>.delayed(const Duration(milliseconds: 70));
      expect(got, isEmpty); // not connected yet
      await s.connect();
      await Future<void>.delayed(const Duration(milliseconds: 90));
      expect(got, isNotEmpty);
      expect(got.every((u) => u.symbol == 'TCS'), isTrue);
      s.disconnect();
      final n = got.length;
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(got.length, n);
      expect(s.status.value, SocketStatus.disconnected);
      s.dispose();
    });

    test('QuoteUpdate parses the server payload', () {
      final u = QuoteUpdate.fromJson(jsonDecode('''
{"symbol":"infy","quote":{
 "price":{"value":1850.1,"unit":"INR","display":"₹1,850.10","source":"NSE","asOf":"2026-01-01T10:00:00Z"},
 "change":{"value":7.5,"unit":"INR","display":"+₹7.50","source":"NSE","asOf":"2026-01-01T10:00:00Z"},
 "changePct":{"value":0.41,"unit":"pct","display":"+0.41%","source":"NSE","asOf":"2026-01-01T10:00:00Z"}}}''') as Map<String, dynamic>);
      expect(u.symbol, 'INFY');
      expect(u.quote.price.value, 1850.1);
    });
  });

  group('live prices', () {
    testWidgets('Company price follows a tick, then leaves the room', (t) async {
      _phone(t);
      final socket = MockSocketService(tickEvery: null);
      await t.pumpWidget(_app('/company/INFY', socket));
      await _settle(t);
      expect(find.text('₹1,842.60'), findsWidgets);

      socket.emit('INFY', 1850.25, 1842.60);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('₹1,850.25'), findsWidgets);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('₹1,842.60'), findsNothing);
    });

    testWidgets('Watchlist row follows a tick', (t) async {
      _phone(t);
      final socket = MockSocketService(tickEvery: null);
      final prefs = InMemoryPrefs()..write('watchlist_symbols', jsonEncode(['INFY']));
      await t.pumpWidget(_app('/watchlist', socket, prefs: prefs));
      await _settle(t);
      expect(find.text('₹1,842.60'), findsOneWidget);

      socket.emit('INFY', 1900, 1842.60);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('₹1,900.00'), findsOneWidget);
      // A stock that is not starred is ignored.
      socket.emit('TCS', 1, 2);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('₹1,900.00'), findsOneWidget);
    });
  });
}
