import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../features/company/data/company_repository.dart';
import '../features/home/data/home_repository.dart';
import '../features/search/data/search_repository.dart';
import '../features/watchlist/data/watchlist_repository.dart';
import '../shared/stores/alerts_store.dart';
import '../shared/stores/recent_store.dart';
import '../shared/stores/watchlist_store.dart';
import 'auth/auth_service.dart';
import 'auth/fake_auth_service.dart';
import 'auth/session_service.dart';
import 'gate/app_gate.dart';
import 'cache/cache_store.dart';
import 'cache/cached_fetcher.dart';
import 'network/api_client.dart';
import 'network/mock_api_client.dart';
import 'realtime/socket_lifecycle.dart';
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
  const AppProviders({super.key, required this.child, this.cache, this.prefs, this.settings, this.socket, this.auth, this.gate});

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
          // Last, so it can reach every store it clears on logout.
          ChangeNotifierProvider<SessionService>(
            lazy: false,
            create: (ctx) {
              final cache = ctx.read<CacheStore>();
              final watchlist = ctx.read<WatchlistStore>();
              final alerts = ctx.read<AlertsStore>();
              final recents = ctx.read<RecentStore>();
              final socket = ctx.read<SocketService>();
              return SessionService(
                auth: ctx.read<AuthService>(),
                api: ctx.read<ApiClient>(),
                onLoggedOut: () async {
                  socket.disconnect();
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
