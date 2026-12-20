import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/app.dart';
import 'package:project_x/core/app_providers.dart';
import 'package:project_x/core/auth/auth_service.dart';
import 'package:project_x/core/auth/fake_auth_service.dart';
import 'package:project_x/core/auth/firebase_auth_service.dart';
import 'package:project_x/core/cache/cache_store.dart';
import 'package:project_x/core/gate/app_gate.dart';
import 'package:project_x/core/realtime/socket_service.dart';
import 'package:project_x/core/router/auth_redirect.dart';
import 'package:project_x/core/router/routes.dart';
import 'package:project_x/core/storage/prefs.dart';
import 'package:project_x/features/auth/domain/validators.dart';
import 'package:project_x/shared/stores/alerts_store.dart';
import 'package:project_x/shared/stores/watchlist_store.dart';
import 'package:project_x/shared/models/alerts.dart';
import 'package:provider/provider.dart';

const _sam = FakeAuthService.demoUser;

String? _go(
  String at, {
  AuthUser? user,
  bool onboarded = true,
  bool verify = false,
  bool ready = true,
  bool loaded = true,
  bool setup = false,
  bool gateLoaded = true,
  GateStatus gate = GateStatus.ok,
}) => authRedirect(
  setupStep: setup,
  gateLoaded: gateLoaded,
  gate: gate,
  location: at,
  authReady: ready,
  flagLoaded: loaded,
  onboarded: onboarded,
  user: user,
  verifyStep: verify,
);

void _phone(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

Widget _app(
  String at, {
  FakeAuthService? auth,
  PrefsStore? prefs,
  CacheStore? cache,
  MockSocketService? socket,
}) => AppProviders(
  auth: auth ?? FakeAuthService(),
  cache: cache ?? InMemoryCacheStore(),
  prefs: prefs ?? InMemoryPrefs(),
  socket: socket ?? MockSocketService(tickEvery: null),
  child: ProjectXApp(initialLocation: at),
);

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await t.pump(const Duration(milliseconds: 350));
  }
}

Future<void> _type(WidgetTester t, int field, String text) async {
  await t.enterText(find.byType(TextField).at(field), text);
  await t.pump();
}

Future<void> _tap(WidgetTester t, String label) async {
  final f = find.text(label).last;
  await t.ensureVisible(f);
  await t.tap(f);
  await _settle(t);
}

T _read<T>(WidgetTester t) =>
    Provider.of<T>(t.element(find.byType(Scaffold).first), listen: false);

void main() {
  setUp(() {
    for (final f in [
      'INFY',
      'home',
      'companies',
      'ACME',
      'ZORG',
      'BLUB',
      'SMPS',
      'DEMP',
      'TSTM',
      'EXMP',
      'MOCK',
      'PLCH',
      'LORM',
    ]) {
      rootBundle.evict('docs/mock/$f.json');
    }
  });

  group('redirect rule', () {
    test('waits on the splash until Firebase answers', () {
      expect(_go(Routes.home, ready: false), Routes.splash);
      expect(_go(Routes.splash, ready: false), isNull);
      expect(
        _go(Routes.home, loaded: false),
        Routes.splash,
      ); // logged out also waits for the flag
      expect(_go(Routes.home, user: _sam, loaded: false), isNull);
    });

    test('logged out: only onboarding and the login family', () {
      for (final r in [
        Routes.home,
        Routes.watchlist,
        Routes.alerts,
        Routes.profile,
        Routes.search,
        '/company/INFY',
        Routes.verifyEmail,
      ]) {
        expect(_go(r), Routes.login, reason: r);
      }
      for (final r in [
        Routes.onboarding,
        Routes.login,
        Routes.signup,
        Routes.forgotPassword,
      ]) {
        expect(_go(r), isNull, reason: r);
      }
      expect(_go(Routes.splash), Routes.login);
    });

    test('first launch sees onboarding before login', () {
      expect(_go(Routes.splash, onboarded: false), Routes.onboarding);
      expect(_go(Routes.login, onboarded: false), Routes.onboarding);
      expect(_go(Routes.home, onboarded: false), Routes.onboarding);
      expect(_go(Routes.onboarding, onboarded: false), isNull);
    });

    test('logged in: auth screens bounce to Home, the app stays', () {
      for (final r in [
        Routes.splash,
        Routes.onboarding,
        Routes.login,
        Routes.signup,
        Routes.forgotPassword,
        Routes.verifyEmail,
      ]) {
        expect(_go(r, user: _sam), Routes.home, reason: r);
      }
      for (final r in [
        Routes.home,
        Routes.alerts,
        '/company/INFY',
        Routes.search,
      ]) {
        expect(_go(r, user: _sam), isNull, reason: r);
      }
    });

    test('a new account is held on "Check your inbox" until it is done', () {
      expect(_go(Routes.signup, user: _sam, verify: true), Routes.verifyEmail);
      expect(_go(Routes.home, user: _sam, verify: true), Routes.verifyEmail);
      expect(_go(Routes.verifyEmail, user: _sam, verify: true), isNull);
    });
  });

  group('redirect rule: setup and the gate', () {
    test('after verify, a new account sees setup once', () {
      expect(_go(Routes.home, user: _sam, setup: true), Routes.setup);
      expect(_go(Routes.setup, user: _sam, setup: true), isNull);
      expect(
        _go(Routes.verifyEmail, user: _sam, setup: true, verify: true),
        isNull,
      ); // verify comes first
      expect(
        _go(Routes.setup, user: _sam),
        Routes.home,
      ); // not new: nothing to set up
    });

    test('force update beats everything, then maintenance', () {
      for (final user in [null, _sam]) {
        expect(
          _go(Routes.home, user: user, gate: GateStatus.updateRequired),
          Routes.update,
        );
        expect(
          _go(Routes.login, user: user, gate: GateStatus.updateRequired),
          Routes.update,
        );
        expect(
          _go(Routes.update, user: user, gate: GateStatus.updateRequired),
          isNull,
        );
        expect(
          _go(Routes.home, user: user, gate: GateStatus.maintenance),
          Routes.maintenance,
        );
        expect(
          _go(Routes.maintenance, user: user, gate: GateStatus.maintenance),
          isNull,
        );
      }
      expect(
        _go(
          Routes.maintenance,
          user: _sam,
          verify: true,
          gate: GateStatus.maintenance,
        ),
        isNull,
      );
    });

    test('when the gate clears, the stop screens lead back in', () {
      expect(_go(Routes.update, user: _sam), Routes.home);
      expect(_go(Routes.maintenance, user: _sam), Routes.home);
      expect(_go(Routes.maintenance), Routes.login);
      expect(_go(Routes.update, onboarded: false), Routes.onboarding);
    });

    test('waits on the splash until the gate has answered', () {
      expect(_go(Routes.home, user: _sam, gateLoaded: false), Routes.splash);
      expect(_go(Routes.splash, user: _sam, gateLoaded: false), isNull);
    });

    test('version compare', () {
      expect(compareVersions('1.2.10', '1.2.9'), greaterThan(0));
      expect(compareVersions('1.0.0', '1.0.0+5'), 0);
      expect(compareVersions('1.0', '1.0.1'), lessThan(0));
      expect(compareVersions('2.0.0', '0.0.0'), greaterThan(0));
      expect(compareVersions('1.0.0', 'junk'), greaterThan(0));
    });
  });

  group('helpers', () {
    test('email and password rules', () {
      expect(isValidEmail('a@b.co'), isTrue);
      expect(isValidEmail('a@b'), isFalse);
      expect(isValidEmail('a b@c.com'), isFalse);
      expect(passwordStrength('short'), PasswordStrength.tooShort);
      expect(passwordStrength('longenough'), PasswordStrength.okay);
      expect(passwordStrength('Longenough123!'), PasswordStrength.strong);
      expect(strengthHint('abc'), contains('8 characters'));
    });

    test('Firebase codes become plain words, never codes', () {
      const cases = {
        'network-request-failed': AuthFailure.offline,
        'wrong-password': AuthFailure.wrongPassword,
        'invalid-credential': AuthFailure.wrongPassword,
        'user-not-found': AuthFailure.noAccount,
        'email-already-in-use': AuthFailure.emailInUse,
        'weak-password': AuthFailure.weakPassword,
        'too-many-requests': AuthFailure.tooManyAttempts,
        'user-disabled': AuthFailure.disabled,
        'invalid-email': AuthFailure.invalidEmail,
        'something-new': AuthFailure.other,
      };
      cases.forEach((code, kind) {
        final e = mapFirebaseAuthError(code);
        expect(e.kind, kind, reason: code);
        expect(
          e.message.contains('-'),
          isFalse,
          reason: 'looks like a code: ${e.message}',
        );
        expect(e.message, isNot(contains('firebase')));
      });
      expect(
        mapFirebaseAuthError('email-already-in-use').message,
        contains('logging in'),
      );
    });
  });

  group('onboarding', () {
    testWidgets('3 cards with Skip, then a disclaimer with no Skip, once', (
      t,
    ) async {
      _phone(t);
      final prefs = InMemoryPrefs();
      await t.pumpWidget(_app(Routes.splash, prefs: prefs));
      await _settle(t);
      expect(
        find.text('Any Indian stock, understood in 30 seconds'),
        findsOneWidget,
      );
      expect(find.text('Skip'), findsOneWidget);

      await _tap(t, 'Next');
      expect(
        find.text('Real numbers. Source and time on every one.'),
        findsOneWidget,
      );
      await _tap(t, 'Skip'); // jumps to the disclaimer
      expect(find.textContaining('Not investment advice'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
      expect(find.text('I understand'), findsOneWidget);

      await _tap(t, 'I understand');
      expect(find.text('Welcome back'), findsOneWidget);
      expect(await prefs.read('onboarding_done'), '1');
    });

    testWidgets('a returning phone goes straight to login', (t) async {
      _phone(t);
      await t.pumpWidget(
        _app(
          Routes.splash,
          prefs: InMemoryPrefs()..write('onboarding_done', '1'),
        ),
      );
      await _settle(t);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.textContaining('Apple'), findsNothing);
      expect(find.text('Continue with Google'), findsOneWidget);
    });
  });

  group('login', () {
    PrefsStore done() => InMemoryPrefs()..write('onboarding_done', '1');

    testWidgets('logged-out deep link to a company lands on login', (t) async {
      _phone(t);
      await t.pumpWidget(_app('/company/INFY', prefs: done()));
      await _settle(t);
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('checks the fields first, then shows plain-words errors', (
      t,
    ) async {
      _phone(t);
      final auth = FakeAuthService();
      await t.pumpWidget(_app(Routes.login, auth: auth, prefs: done()));
      await _settle(t);
      await _tap(t, 'Log in');
      expect(find.text('Enter a valid email'), findsOneWidget);
      expect(find.text('Enter your password'), findsOneWidget);

      await _type(t, 0, 'nobody@x.com');
      await _type(t, 1, 'password1');
      await _tap(t, 'Log in');
      expect(
        find.text('No account with this email. Create one instead.'),
        findsOneWidget,
      );

      await _type(t, 0, 'sam@example.com');
      await _type(t, 1, 'wrongpass');
      await _tap(t, 'Log in');
      expect(find.textContaining('password is not right'), findsOneWidget);

      auth.offline = true;
      await _type(t, 1, 'password1');
      await _tap(t, 'Log in');
      expect(find.textContaining('No internet'), findsOneWidget);
      expect(auth.user, isNull);
    });

    testWidgets('log in lands on Home, and the session greets by name', (
      t,
    ) async {
      _phone(t);
      await t.pumpWidget(_app(Routes.login, prefs: done()));
      await _settle(t);
      await _type(t, 0, 'sam@example.com');
      await _type(t, 1, 'password1');
      await _tap(t, 'Log in');
      await _settle(t);
      expect(find.text('Welcome back'), findsNothing);
      expect(find.text('Your stocks today'), findsOneWidget);
    });

    testWidgets('Google sign-in works and Forgot password opens', (t) async {
      _phone(t);
      final auth = FakeAuthService();
      await t.pumpWidget(_app(Routes.login, auth: auth, prefs: done()));
      await _settle(t);
      await _tap(t, 'Forgot password?');
      expect(find.text('Reset your password'), findsOneWidget);
      await _type(t, 0, 'not an email');
      await _tap(t, 'Send reset link');
      expect(find.text('Enter a valid email'), findsOneWidget);
      await _type(t, 0, 'sam@example.com');
      await _tap(t, 'Send reset link');
      expect(auth.resets, ['sam@example.com']);
      expect(find.text('Check your inbox'), findsOneWidget);
      await _tap(t, 'Back to log in');
      expect(find.text('Welcome back'), findsOneWidget);

      await _tap(t, 'Continue with Google');
      expect(auth.user?.method, SignInMethod.google);
      expect(find.text('Your stocks today'), findsOneWidget);
    });
  });

  group('sign up and verify', () {
    PrefsStore done() => InMemoryPrefs()..write('onboarding_done', '1');

    testWidgets(
      'validates, signs up, lands on Check your inbox, then Home once verified',
      (t) async {
        _phone(t);
        final auth = FakeAuthService();
        await t.pumpWidget(_app(Routes.login, auth: auth, prefs: done()));
        await _settle(t);
        await _tap(t, 'Create account');
        expect(find.text('Create your account'), findsOneWidget);

        await _tap(t, 'Create account');
        expect(find.text('Enter your name'), findsOneWidget);
        expect(
          find.text('Please accept the Terms and Privacy Policy to continue'),
          findsOneWidget,
        );

        await _type(t, 0, 'Sam Patel');
        await _type(t, 1, 'sam@example.com');
        await _type(t, 2, 'short');
        await _tap(t, 'Create account');
        expect(find.text('Use at least 8 characters'), findsOneWidget);
        await _type(t, 2, 'Longenough123!');
        expect(find.text('Strong'), findsOneWidget);
        await _type(t, 3, 'different');
        await _tap(t, 'Create account');
        expect(find.text('The passwords do not match'), findsOneWidget);
        await _type(t, 3, 'Longenough123!');
        await _tap(t, 'I accept the Terms and the Privacy Policy');
        await _tap(t, 'Create account');

        expect(auth.user?.emailVerified, isFalse);
        expect(auth.verificationsSent, 1);
        expect(find.text('Check your inbox'), findsOneWidget);
        expect(find.textContaining('sam@example.com'), findsOneWidget);

        // Resend is on a cooldown right after sign-up.
        expect(find.textContaining('Resend email ('), findsOneWidget);

        await _tap(t, "I've verified");
        expect(find.textContaining('Not verified yet'), findsOneWidget);
        auth.verifiedOnServer = true;
        await _tap(t, "I've verified");
        // A new account goes on to the first-time setup.
        expect(find.text('Welcome to Project X'), findsOneWidget);
        await _tap(t, 'Skip');
        expect(find.text('Your stocks today'), findsOneWidget);
      },
    );

    testWidgets('an email already in use says so and offers log in', (t) async {
      _phone(t);
      await t.pumpWidget(_app(Routes.login, prefs: done()));
      await _settle(t);
      await _tap(t, 'Create account');
      await _type(t, 0, 'Sam');
      await _type(t, 1, 'taken@x.com');
      await _type(t, 2, 'Longenough123!');
      await _type(t, 3, 'Longenough123!');
      await _tap(t, 'I accept the Terms and the Privacy Policy');
      await _tap(t, 'Create account');
      expect(find.textContaining('already has an account'), findsOneWidget);
      expect(find.text('Log in instead'), findsOneWidget);
    });

    testWidgets('Skip for now lets an unverified user browse', (t) async {
      _phone(t);
      final auth = FakeAuthService();
      await t.pumpWidget(_app(Routes.login, auth: auth, prefs: done()));
      await _settle(t);
      await _tap(t, 'Create account');
      await _type(t, 0, 'Sam');
      await _type(t, 1, 'sam@example.com');
      await _type(t, 2, 'Longenough123!');
      await _type(t, 3, 'Longenough123!');
      await _tap(t, 'I accept the Terms and the Privacy Policy');
      await _tap(t, 'Create account');
      await _tap(t, 'Skip for now');
      expect(find.text('Welcome to Project X'), findsOneWidget);
      await _tap(t, 'Skip');
      expect(find.text('Your stocks today'), findsOneWidget);
      expect(auth.user?.emailVerified, isFalse);
    });
  });

  group('log out', () {
    testWidgets(
      'clears cache, watchlist, alerts, recents and the socket, then shows login',
      (t) async {
        _phone(t);
        final cache = InMemoryCacheStore();
        final socket = MockSocketService(tickEvery: null);
        await t.pumpWidget(
          _app(
            Routes.profile,
            auth: FakeAuthService(signedIn: _sam),
            cache: cache,
            socket: socket,
            prefs: InMemoryPrefs()..write('onboarding_done', '1'),
          ),
        );
        await _settle(t);
        await cache.write('company_INFY', {'a': 1});
        _read<WatchlistStore>(t).toggle('TCS');
        _read<AlertsStore>(
          t,
        ).create(symbol: 'INFY', type: AlertType.priceAbove, value: 1900);
        expect(socket.status.value, SocketStatus.connected);
        expect(find.text(_sam.email), findsOneWidget);

        await _tap(t, 'Log out'); // the row opens a confirm sheet
        await _tap(t, 'Log out'); // the sheet's button
        await _settle(t);

        expect(find.text('Welcome back'), findsOneWidget);
        expect(await cache.read('company_INFY'), isNull);
        expect(_read<WatchlistStore>(t).symbols, isEmpty);
        expect(_read<AlertsStore>(t).active, isEmpty);
        expect(socket.status.value, SocketStatus.disconnected);
        expect(_read<AuthService>(t).user, isNull);
      },
    );
  });

  group('first-time setup', () {
    PrefsStore done() => InMemoryPrefs()..write('onboarding_done', '1');

    testWidgets('name is filled in, level is saved, Continue lands on Home', (
      t,
    ) async {
      _phone(t);
      final auth = FakeAuthService();
      final prefs = done();
      await t.pumpWidget(_app(Routes.login, auth: auth, prefs: prefs));
      await _settle(t);
      await _tap(t, 'Create account');
      await _type(t, 0, 'Sam Patel');
      await _type(t, 1, 'sam@example.com');
      await _type(t, 2, 'Longenough123!');
      await _type(t, 3, 'Longenough123!');
      await _tap(t, 'I accept the Terms and the Privacy Policy');
      await _tap(t, 'Create account');
      await _tap(t, 'Skip for now');

      expect(find.text('Welcome to Project X'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Sam Patel'), findsOneWidget);
      expect(find.text('Just starting'), findsOneWidget);
      expect(
        find.textContaining('accept the Terms'),
        findsNothing,
      ); // email users already did

      await t.enterText(find.byType(TextField).first, 'Samuel Patel');
      await _tap(t, 'Few years');
      await _tap(t, 'Continue');
      expect(auth.user?.name, 'Samuel Patel');
      expect(await prefs.read('investor_level'), 'fewYears');
      expect(find.text('Your stocks today'), findsOneWidget);
    });

    testWidgets('a first Google sign-in has to accept the Terms', (t) async {
      _phone(t);
      final auth = FakeAuthService()..googleIsNew = true;
      await t.pumpWidget(_app(Routes.login, auth: auth, prefs: done()));
      await _settle(t);
      await _tap(t, 'Continue with Google');
      expect(find.text('Welcome to Project X'), findsOneWidget);
      await _tap(t, 'Skip');
      expect(
        find.text('Please accept the Terms and Privacy Policy to continue'),
        findsOneWidget,
      );
      await _tap(t, 'I accept the Terms and the Privacy Policy');
      await _tap(t, 'Skip');
      expect(find.text('Your stocks today'), findsOneWidget);
      expect(auth.needsSetup, isFalse);
    });
  });

  group('update and maintenance screens', () {
    Widget app(FakeAppGate gate, {String at = Routes.home}) => AppProviders(
      auth: FakeAuthService(signedIn: _sam),
      gate: gate,
      cache: InMemoryCacheStore(),
      prefs: InMemoryPrefs(),
      socket: MockSocketService(tickEvery: null),
      child: ProjectXApp(initialLocation: at),
    );

    testWidgets('force update replaces the app, with an Update button', (
      t,
    ) async {
      _phone(t);
      await t.pumpWidget(app(FakeAppGate(status: GateStatus.updateRequired)));
      await _settle(t);
      expect(find.text('A new version is ready'), findsOneWidget);
      expect(find.text('Update'), findsOneWidget);
      expect(find.text('Your stocks today'), findsNothing);
    });

    testWidgets(
      'maintenance shows the message and last updated time, and clears when over',
      (t) async {
        _phone(t);
        final gate = FakeAppGate(
          status: GateStatus.maintenance,
          message: 'Upgrading our servers.',
          at: DateTime.utc(2026, 12, 20, 10, 0),
        );
        await t.pumpWidget(app(gate));
        await _settle(t);
        expect(find.text('Back in a few minutes'), findsOneWidget);
        expect(find.text('Upgrading our servers.'), findsOneWidget);
        expect(find.textContaining('Last updated'), findsOneWidget);

        await _tap(t, 'Try again');
        expect(gate.refreshes, 1);
        gate.status = GateStatus.ok;
        await _settle(t);
        expect(find.text('Your stocks today'), findsOneWidget);
      },
    );
  });
}
