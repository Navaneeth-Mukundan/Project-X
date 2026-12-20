import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/app.dart';
import 'package:project_x/core/app_providers.dart';
import 'package:project_x/core/auth/auth_service.dart';
import 'package:project_x/core/auth/fake_auth_service.dart';
import 'package:project_x/core/cache/cache_store.dart';
import 'package:project_x/core/network/mock_api_client.dart';
import 'package:project_x/core/push/push_coordinator.dart';
import 'package:project_x/core/push/push_service.dart';
import 'package:project_x/core/realtime/socket_service.dart';
import 'package:project_x/core/router/deep_links.dart';
import 'package:project_x/core/storage/prefs.dart';
import 'package:project_x/core/utils/external_actions.dart';
import 'package:project_x/core/utils/formatters.dart';
import 'package:project_x/core/widgets/widgets.dart';
import 'package:project_x/shared/models/glossary.dart';
import 'package:project_x/shared/models/metric.dart';
import 'package:project_x/shared/models/settings.dart';
import 'package:project_x/shared/stores/settings_store.dart';
import 'package:project_x/shared/stores/watchlist_store.dart';
import 'package:provider/provider.dart';

const _sam = FakeAuthService.demoUser;

void _phone(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 350));
  }
}

class _Rig {
  _Rig({AuthUser? user = _sam, PushService? push, PrefsStore? prefs})
      : auth = FakeAuthService(signedIn: user),
        push = push ?? FakePushService(),
        prefs = prefs ?? (InMemoryPrefs()..write('onboarding_done', '1'));
  final FakeAuthService auth;
  final PushService push;
  final PrefsStore prefs;
  final api = MockApiClient(latency: () => Duration.zero);
  final links = DeepLinks();
  final actions = FakeExternalActions();

  Widget app(String at) => AppProviders(
        auth: auth,
        api: api,
        push: push,
        links: links,
        actions: actions,
        cache: InMemoryCacheStore(),
        prefs: prefs,
        socket: MockSocketService(tickEvery: null),
        child: ProjectXApp(initialLocation: at),
      );
}

S _read<S>(WidgetTester t) => Provider.of<S>(t.element(find.byType(Scaffold).first), listen: false);

Future<void> _tap(WidgetTester t, String text) async {
  final f = find.text(text).last;
  await t.ensureVisible(f);
  await t.tap(f);
  await _settle(t);
}

void main() {
  setUp(() {
    for (final f in ['INFY', 'home', 'companies', 'glossary', 'TSTM']) {
      rootBundle.evict('docs/mock/$f.json');
    }
  });

  group('deep links', () {
    test('company and alerts map to routes; anything else is refused', () {
      expect(routeForLink('projectx://company/INFY'), '/company/INFY');
      expect(routeForLink('projectx://company/infy'), '/company/INFY');
      expect(routeForLink('projectx://company/BSE:500325'), '/company/BSE%3A500325');
      expect(routeForLink('projectx://alerts'), '/alerts');
      expect(routeForLink('projectx://company'), isNull);
      expect(routeForLink('projectx://company/../x y'), isNull);
      expect(routeForLink('https://evil.example/company/INFY'), isNull);
      expect(routeForLink('projectx://settings'), isNull);
    });

    testWidgets('killed: a link that arrives on the splash opens once the app is ready', (t) async {
      _phone(t);
      final rig = _Rig()..links.submit('projectx://company/INFY');
      await t.pumpWidget(rig.app('/splash'));
      await _settle(t);
      expect(find.text('NSE · INFY'), findsOneWidget);
      expect(rig.links.pending, isNull);
    });

    testWidgets('killed: the push that launched the app is opened', (t) async {
      _phone(t);
      final push = FakePushService()..initial = 'projectx://alerts';
      final rig = _Rig(push: push);
      await t.pumpWidget(rig.app('/splash'));
      await _settle(t);
      expect(find.text('0 of 20 alerts set'), findsOneWidget);
    });

    testWidgets('background and foreground: a tapped push opens its screen over any tab', (t) async {
      _phone(t);
      final push = FakePushService();
      final rig = _Rig(push: push);
      await t.pumpWidget(rig.app('/profile'));
      await _settle(t);
      push.tap('projectx://company/TSTM');
      await _settle(t);
      expect(find.text('NSE · TSTM'), findsOneWidget);
      push.tap('projectx://alerts');
      await _settle(t);
      expect(find.text('0 of 20 alerts set'), findsOneWidget);
    });

    testWidgets('signed out: the link is dropped, not kept for the next login', (t) async {
      _phone(t);
      final rig = _Rig(user: null);
      await t.pumpWidget(rig.app('/login'));
      await _settle(t);
      rig.links.submit('projectx://company/INFY');
      await _settle(t);
      expect(rig.links.pending, isNull);
      expect(find.text('NSE · INFY'), findsNothing);
    });
  });

  group('push permission and token', () {
    PushCoordinator build(FakePushService push, FakeAuthService auth, MockApiClient api, WatchlistStore w, PrefsStore p) =>
        PushCoordinator(push: push, api: api, auth: auth, watchlist: w, prefs: p, links: DeepLinks());

    test('asks after the first star only, never on start', () async {
      final push = FakePushService(answer: PushPermission.granted);
      final api = MockApiClient(latency: () => Duration.zero);
      final prefs = InMemoryPrefs();
      final w = WatchlistStore(prefs);
      final c = build(push, FakeAuthService(signedIn: _sam), api, w, prefs);
      await c.start();
      expect(push.prompts, 0);
      w.toggle('INFY');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(push.prompts, 1);
      expect(c.enabled, isTrue);
      expect(api.devices, ['fake-fcm-token']); // saved through /devices
      w.toggle('TCS');
      w.toggle('INFY');
      w.toggle('INFY');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(push.prompts, 1, reason: 'asked once in the life of the install');
      c.dispose();
    });

    test('a "no" is respected and nothing is registered', () async {
      final push = FakePushService(answer: PushPermission.denied);
      final api = MockApiClient(latency: () => Duration.zero);
      final prefs = InMemoryPrefs();
      final w = WatchlistStore(prefs);
      final c = build(push, FakeAuthService(signedIn: _sam), api, w, prefs);
      await c.start();
      w.toggle('INFY');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(c.enabled, isFalse);
      expect(api.devices, isEmpty);
      c.dispose();
    });

    test('unverified email: no token until verified; refresh and logout keep /devices in step', () async {
      const unverified =
          AuthUser(uid: 'u', email: 'a@b.com', name: 'A', emailVerified: false, method: SignInMethod.password);
      final push = FakePushService(current: PushPermission.granted);
      final api = MockApiClient(latency: () => Duration.zero);
      final auth = FakeAuthService(signedIn: unverified);
      final c = build(push, auth, api, WatchlistStore(InMemoryPrefs()), InMemoryPrefs());
      await c.start();
      expect(api.devices, isEmpty);

      auth.verifiedOnServer = true;
      await auth.checkVerified(); // listener registers the token
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(api.devices, ['fake-fcm-token']);

      push.refreshToken('t2');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(api.devices, contains('t2'));

      await c.unregister();
      expect(api.devices, isNot(contains('t2')));
      expect(push.tokenDeleted, isTrue);
      c.dispose();
    });

    test('tapped notifications become deep links', () async {
      final push = FakePushService(current: PushPermission.granted)..initial = 'projectx://alerts';
      final links = DeepLinks();
      final c = PushCoordinator(
        push: push,
        api: MockApiClient(latency: () => Duration.zero),
        auth: FakeAuthService(signedIn: _sam),
        watchlist: WatchlistStore(InMemoryPrefs()),
        prefs: InMemoryPrefs(),
        links: links,
      );
      await c.start();
      expect(links.take(), '/alerts');
      push.tap('projectx://company/INFY');
      await Future<void>.delayed(Duration.zero);
      expect(links.take(), '/company/INFY');
      c.dispose();
    });
  });

  group('glossary', () {
    late List<GlossaryTerm> terms;
    setUpAll(() {
      final raw = jsonDecode(File('docs/mock/glossary.json').readAsStringSync()) as Map<String, dynamic>;
      terms = GlossaryData.fromJson(raw).terms;
    });

    test('30 terms, each with a meaning, an example and a place', () {
      expect(terms.length, 30);
      expect(terms.map((t) => t.key).toSet().length, 30);
      for (final t in terms) {
        expect(t.meaning, isNotEmpty);
        expect(t.example, matches(RegExp(r'\d')), reason: '${t.term} needs numbers in its example');
        expect(t.seenIn, isNotEmpty);
      }
    });

    test('copy explains, never advises', () {
      final banned = RegExp(r'\b(buy|sell|target|should|recommend)', caseSensitive: false);
      for (final t in terms) {
        for (final s in [t.meaning, t.example, t.seenIn]) {
          expect(banned.hasMatch(s), isFalse, reason: '${t.term}: $s');
        }
      }
    });

    test('every InfoDot term in the app resolves; aliases and search work', () {
      for (final n in ['PE ratio', 'TTM', 'Debt to equity', 'Dividend yield']) {
        expect(terms.find(n), isNotNull, reason: n);
      }
      expect(terms.find('p/e')!.key, 'pe');
      expect(terms.search('pledg').first.key, 'pledging');
      expect(terms.search('zzzz'), isEmpty);
      expect(terms.search(''), hasLength(30));
    });
  });

  test('number format: lakh crore only above 1 lakh crore', () {
    Metric m(double v, String d) => Metric(value: v, unit: MetricUnit.inrCr, display: d, asOf: DateTime.utc(2026));
    expect(metricDisplay(m(720000, '₹7,20,000 Cr'), NumberFormatPref.lakhCrore), '₹7.2 Lakh Cr');
    expect(metricDisplay(m(26000, '₹26,000 Cr'), NumberFormatPref.lakhCrore), '₹26,000 Cr');
    expect(metricDisplay(m(720000, '₹7,20,000 Cr'), NumberFormatPref.crore), '₹7,20,000 Cr');
  });

  group('screens', () {
    testWidgets('ⓘ opens the glossary sheet with meaning, example and where', (t) async {
      _phone(t);
      final rig = _Rig();
      await t.pumpWidget(rig.app('/company/INFY'));
      await _settle(t);
      await t.scrollUntilVisible(find.text('Valuation (PE)'), 300, scrollable: find.byType(Scrollable).first);
      await t.ensureVisible(find.text('Valuation (PE)'));
      await t.pump();
      await t.tap(find.text('Valuation (PE)'));
      await _settle(t);
      await t.tap(find.byType(InfoDot).last);
      await _settle(t);
      expect(find.text('PE ratio'), findsWidgets);
      expect(find.textContaining('rupees you pay'), findsOneWidget);
      expect(find.text('WHERE YOU SEE IT IN THE APP'), findsOneWidget);
    });

    testWidgets('Help → Glossary is searchable', (t) async {
      _phone(t);
      final rig = _Rig();
      await t.pumpWidget(rig.app('/profile/help/glossary'));
      await _settle(t);
      expect(find.text('PE ratio'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'pledg');
      await t.pump();
      expect(find.text('Pledging'), findsOneWidget);
      expect(find.text('PE ratio'), findsNothing);
      await t.enterText(find.byType(TextField), 'qqqq');
      await t.pump();
      expect(find.textContaining('No term matches'), findsOneWidget);
    });

    testWidgets('Profile shows the account, Rate and Share go out, About has licenses and gallery', (t) async {
      _phone(t);
      final rig = _Rig();
      await t.pumpWidget(rig.app('/profile'));
      await _settle(t);
      expect(find.text('Sam Patel'), findsOneWidget);
      expect(find.text('sam@example.com'), findsOneWidget);
      await _tap(t, 'Rate the app');
      expect(rig.actions.opened.single, 'https://example.com/store'); // the gate's store_url
      await _tap(t, 'Share the app');
      expect(rig.actions.shared.single, contains('Project X'));

      await _tap(t, 'About');
      expect(find.text('Open source licenses'), findsOneWidget);
      expect(find.text('Widget gallery'), findsOneWidget); // debug build
      await _tap(t, 'Privacy policy');
      expect(rig.actions.opened.last, contains('privacy'));
    });

    testWidgets('Account: change the name', (t) async {
      _phone(t);
      final rig = _Rig();
      await t.pumpWidget(rig.app('/profile/account'));
      await _settle(t);
      await t.enterText(find.byType(TextField).first, 'Sam P');
      await t.pump();
      await _tap(t, 'Save name');
      expect(rig.auth.user!.name, 'Sam P');
    });

    testWidgets('Change password: checks, wrong current password, success', (t) async {
      _phone(t);
      final rig = _Rig();
      await t.pumpWidget(rig.app('/profile/change-password'));
      await _settle(t);
      await t.enterText(find.byType(TextField).at(0), 'oldpass12');
      await t.enterText(find.byType(TextField).at(1), 'newpass123');
      await t.enterText(find.byType(TextField).at(2), 'different1');
      await _tap(t, 'Change password');
      expect(find.text('The two passwords do not match'), findsOneWidget);

      await t.enterText(find.byType(TextField).at(0), 'wrongpass');
      await t.enterText(find.byType(TextField).at(2), 'newpass123');
      await _tap(t, 'Change password');
      expect(find.text('That is not your current password'), findsOneWidget);
      expect(rig.auth.passwordChangedTo, isNull);

      await t.enterText(find.byType(TextField).at(0), 'oldpass12');
      await _tap(t, 'Change password');
      expect(rig.auth.passwordChangedTo, 'newpass123');
    });

    testWidgets('Notifications: toggles and quiet hours are saved and sent to /me', (t) async {
      _phone(t);
      final rig = _Rig();
      await t.pumpWidget(rig.app('/profile/notifications'));
      await _settle(t);
      await _tap(t, 'Red flags');
      await _tap(t, 'Quiet hours');
      final n = _read<SettingsStore>(t).notifications;
      expect(n.redFlags, isFalse);
      expect(n.quietOn, isTrue);
      expect(find.text('From'), findsOneWidget);
      final saved = jsonDecode((await rig.prefs.read('settings_v1'))!) as Map<String, dynamic>;
      expect((saved['notifications'] as Map)['redFlags'], false);
      final me = (await t.runAsync(() => rig.api.get<Map<String, dynamic>>('/me', parser: (j) => j as Map<String, dynamic>)))!;
      expect((me['prefs'] as Map)['redFlags'], false);
      expect((me['prefs'] as Map)['quietFrom'], '22:00');
    });

    testWidgets('Notifications: an off permission shows a note and Allow asks', (t) async {
      _phone(t);
      final push = FakePushService(answer: PushPermission.granted);
      final rig = _Rig(push: push);
      await t.pumpWidget(rig.app('/profile/notifications'));
      await _settle(t);
      expect(find.text('Allow notifications'), findsOneWidget);
      await _tap(t, 'Allow notifications');
      expect(push.prompts, 1);
      expect(find.text('Allow notifications'), findsNothing);
    });

    testWidgets('Preferences: default chart range is used when a company opens', (t) async {
      _phone(t);
      final rig = _Rig();
      await t.pumpWidget(rig.app('/profile/preferences'));
      await _settle(t);
      await _tap(t, '1M');
      expect(_read<SettingsStore>(t).preferences.chartRange.label, '1M');
      rig.links.submit('projectx://company/INFY');
      await _settle(t);
      expect(find.text('NSE · INFY'), findsOneWidget);
      final pill = t.widget<Semantics>(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Range 1M').first);
      expect(pill.properties.selected, isTrue);
    });

    testWidgets('Contact support and Report wrong data post to /feedback', (t) async {
      _phone(t);
      final rig = _Rig();
      await t.pumpWidget(rig.app('/profile/help/contact'));
      await _settle(t);
      await _tap(t, 'Send');
      expect(find.textContaining('at least 10'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'The chart did not load for me today');
      await _tap(t, 'Send');
      expect(rig.api.feedback.single['type'], 'support');
      expect(find.text('Message sent'), findsOneWidget);
      expect(find.textContaining('48 hours'), findsOneWidget);

      final rig2 = _Rig();
      await t.pumpWidget(const SizedBox()); // a fresh app, not a rebuild of the first
      await t.pumpWidget(rig2.app('/profile/help/report?symbol=infy&metric=PE%20ratio'));
      await _settle(t);
      await t.tap(find.widgetWithText(XChip, 'Home')); // not the tab with the same name
      await t.pump();
      await _tap(t, 'Send report');
      final f = rig2.api.feedback.single;
      expect([f['type'], f['symbol'], f['screen'], f['metric']], ['wrongData', 'INFY', 'Home', 'PE ratio']);
    });

    testWidgets('Log out: asks first, takes the push token off, then shows login', (t) async {
      _phone(t);
      final push = FakePushService(current: PushPermission.granted);
      final rig = _Rig(push: push);
      await t.pumpWidget(rig.app('/profile'));
      await _settle(t);
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump(const Duration(milliseconds: 400));
      expect(rig.api.devices, ['fake-fcm-token']);
      await _tap(t, 'Log out');
      expect(find.text('Cancel'), findsOneWidget);
      await _tap(t, 'Cancel');
      expect(rig.auth.user, isNotNull);
      await _tap(t, 'Log out');
      await _tap(t, 'Log out');
      expect(rig.auth.user, isNull);
      expect(rig.api.devices, isEmpty);
      expect(push.tokenDeleted, isTrue);
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('Delete account: needs DELETE and the password, then removes everything', (t) async {
      _phone(t);
      final rig = _Rig();
      await t.pumpWidget(rig.app('/profile/delete'));
      await _settle(t);
      // Button is disabled until DELETE is typed.
      await t.tap(find.text('Delete my account'));
      await _settle(t);
      expect(rig.auth.deleted, isFalse);

      await t.enterText(find.byType(TextField).at(0), 'DELETE');
      await t.enterText(find.byType(TextField).at(1), 'wrongpass');
      await t.pump();
      await _tap(t, 'Delete my account');
      expect(find.text('That is not your password'), findsOneWidget);
      expect(rig.api.accountDeleted, isFalse, reason: 're-authentication comes first');
      expect(rig.auth.deleted, isFalse);

      await t.enterText(find.byType(TextField).at(1), 'rightpass1');
      await _tap(t, 'Delete my account');
      expect(rig.api.accountDeleted, isTrue);
      expect(rig.auth.deleted, isTrue);
      expect(find.text('Welcome back'), findsOneWidget);
    });
  });
}
