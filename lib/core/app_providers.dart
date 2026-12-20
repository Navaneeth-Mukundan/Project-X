import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../features/company/data/company_repository.dart';
import '../features/home/data/home_repository.dart';
import '../features/learn/data/glossary_repository.dart';
import '../features/learn/data/glossary_store.dart';
import '../features/profile/data/feedback_repository.dart';
import '../features/search/data/search_repository.dart';
import '../features/watchlist/data/watchlist_repository.dart';
import '../shared/stores/alerts_store.dart';
import '../shared/stores/recent_store.dart';
import '../shared/stores/settings_store.dart';
import '../shared/stores/watchlist_store.dart';
import 'auth/auth_service.dart';
import 'auth/fake_auth_service.dart';
import 'auth/session_service.dart';
import 'gate/app_gate.dart';
import 'cache/cache_store.dart';
import 'cache/cached_fetcher.dart';
import 'network/api_client.dart';
import 'network/mock_api_client.dart';
import 'push/push_coordinator.dart';
import 'push/push_service.dart';
import 'realtime/socket_lifecycle.dart';
import 'router/deep_links.dart';
import 'utils/external_actions.dart';
import 'realtime/socket_service.dart';
import 'storage/onboarding_flag.dart';
import 'storage/prefs.dart';

/// Dev switches for the mock API (shown in the gallery). Step 7 deletes this.
class MockSettings extends ChangeNotifier {
  bool _slow = false;
  bool _networkDown = false;

  bool get slow => _slow;
  bool get networkDown => _networkDown;

  set slow(bool v) {
    _slow = v;
    notifyListeners();
  }

  set networkDown(bool v) {
    _networkDown = v;
    notifyListeners();
  }
}

/// App-root wiring for shared services: ApiClient → CacheStore →
/// CachedFetcher → repositories. Screens get their own ChangeNotifier
/// controllers and read these services from here.
///
/// [cache], [prefs] and [settings] exist so tests can inject in-memory stores
/// and pre-set mock switches.
class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.child, this.cache, this.prefs, this.settings, this.socket, this.auth, this.gate, this.api, this.push, this.links, this.actions});

  final Widget child;
  final CacheStore? cache;
  final PrefsStore? prefs;
  final MockSettings? settings;

  /// Tests pass a non-ticking [MockSocketService] so no timers stay pending.
  final SocketService? socket;

  /// Real Firebase auth in the app; tests default to a signed-in fake.
  final AuthService? auth;

  /// Remote Config in the app; tests default to "all clear".
  final AppGate? gate;

  /// Tests pass their own [MockApiClient] to look at what was sent.
  final ApiClient? api;

  /// Firebase Messaging in the app; tests and desktop use [FakePushService].
  final PushService? push;

  /// Tests submit links here; the app feeds it from system links and pushes.
  final DeepLinks? links;

  /// Web pages, the store and the share sheet; tests pass a fake.
  final ExternalActions? actions;

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          if (settings != null)
            ChangeNotifierProvider<MockSettings>.value(value: settings!)
          else
            ChangeNotifierProvider<MockSettings>(create: (_) => MockSettings()),
          Provider<CacheStore>(create: (_) => cache ?? HiveCacheStore()),
          Provider<ApiClient>(
            create: (ctx) {
              if (api != null) return api!;
              final s = ctx.read<MockSettings>();
              return MockApiClient(
                latency: () => s.slow
                    ? const Duration(seconds: 4)
                    : const Duration(milliseconds: 250),
                networkDown: () => s.networkDown,
              );
            },
          ),
          Provider<SocketService>(
            create: (_) => socket ?? MockSocketService(),
            dispose: (_, s) => s.dispose(),
          ),
          ChangeNotifierProvider<AuthService>(
            create: (_) => auth ?? FakeAuthService(signedIn: FakeAuthService.demoUser),
          ),
          ChangeNotifierProvider<AppGate>(
            create: (_) => gate ?? FakeAppGate(),
          ),
          Provider<CachedFetcher>(
            create: (ctx) => CachedFetcher(ctx.read<ApiClient>(), ctx.read<CacheStore>()),
          ),
          Provider<CompanyRepository>(
            create: (ctx) => CompanyRepository(ctx.read<CachedFetcher>()),
          ),
          Provider<SearchRepository>(
            create: (ctx) => SearchRepository(ctx.read<CachedFetcher>()),
          ),
          Provider<HomeRepository>(
            create: (ctx) => HomeRepository(ctx.read<CachedFetcher>()),
          ),
          Provider<WatchlistRepository>(
            create: (ctx) => WatchlistRepository(ctx.read<CompanyRepository>()),
          ),
          Provider<PrefsStore>(create: (_) => prefs ?? HivePrefs()),
          Provider<ExternalActions>(create: (_) => actions ?? SystemExternalActions()),
          if (links != null)
            ChangeNotifierProvider<DeepLinks>.value(value: links!)
          else
            ChangeNotifierProvider<DeepLinks>(create: (_) => DeepLinks()),
          Provider<GlossaryRepository>(create: (ctx) => GlossaryRepository(ctx.read<CachedFetcher>())),
          ChangeNotifierProvider<GlossaryStore>(create: (ctx) => GlossaryStore(ctx.read<GlossaryRepository>())),
          Provider<FeedbackRepository>(create: (ctx) => FeedbackRepository(ctx.read<ApiClient>())),
          ChangeNotifierProvider<SettingsStore>(
            create: (ctx) => SettingsStore(ctx.read<PrefsStore>(), ctx.read<ApiClient>(), ctx.read<AuthService>())..load(),
          ),
          ChangeNotifierProvider<RecentStore>(
            create: (ctx) => RecentStore(ctx.read<PrefsStore>())..load(),
          ),
          ChangeNotifierProvider<WatchlistStore>(
            create: (ctx) => WatchlistStore(ctx.read<PrefsStore>())..load(),
          ),
          ChangeNotifierProvider<AlertsStore>(
            create: (ctx) => AlertsStore(ctx.read<PrefsStore>())..load(),
          ),
          ChangeNotifierProvider<OnboardingFlag>(
            create: (ctx) => OnboardingFlag(ctx.read<PrefsStore>())..load(),
          ),
          ChangeNotifierProvider<PushCoordinator>(
            lazy: false,
            create: (ctx) => PushCoordinator(
              push: push ?? FakePushService(),
              api: ctx.read<ApiClient>(),
              auth: ctx.read<AuthService>(),
              watchlist: ctx.read<WatchlistStore>(),
              prefs: ctx.read<PrefsStore>(),
              links: ctx.read<DeepLinks>(),
            )..start(),
          ),
          // Last, so it can reach every store it clears on logout.
          ChangeNotifierProvider<SessionService>(
            lazy: false,
            create: (ctx) {
              final cache = ctx.read<CacheStore>();
              final watchlist = ctx.read<WatchlistStore>();
              final alerts = ctx.read<AlertsStore>();
              final recents = ctx.read<RecentStore>();
              final socket = ctx.read<SocketService>();
              final settings = ctx.read<SettingsStore>();
              final pushes = ctx.read<PushCoordinator>();
              return SessionService(
                auth: ctx.read<AuthService>(),
                api: ctx.read<ApiClient>(),
                beforeLogOut: pushes.unregister,
                onLoggedOut: () async {
                  socket.disconnect();
                  settings.clearAll();
                  watchlist.clearAll();
                  alerts.clearAll();
                  recents.clearAll();
                  await cache.clear();
                },
              );
            },
          ),
        ],
        child: SocketLifecycle(child: child),
      );
}
