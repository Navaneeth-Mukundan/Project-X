import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../features/company/data/company_repository.dart';
import 'cache/cache_store.dart';
import 'cache/cached_fetcher.dart';
import 'network/api_client.dart';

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
/// [cache] and [settings] exist so tests can inject an in-memory cache and
/// pre-set mock switches.
class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.child, this.cache, this.settings});

  final Widget child;
  final CacheStore? cache;
  final MockSettings? settings;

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
          Provider<CachedFetcher>(
            create: (ctx) => CachedFetcher(ctx.read<ApiClient>(), ctx.read<CacheStore>()),
          ),
          Provider<CompanyRepository>(
            create: (ctx) => CompanyRepository(ctx.read<CachedFetcher>()),
          ),
        ],
        child: child,
      );
}
