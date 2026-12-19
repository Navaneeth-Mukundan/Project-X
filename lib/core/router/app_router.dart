import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/alerts/presentation/alerts_screen.dart';
import '../../features/company/presentation/company_screen.dart';
import '../../features/gallery/gallery_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../features/shell/placeholder_screens.dart';
import '../../features/watchlist/presentation/watchlist_screen.dart';
import 'routes.dart';

/// 4 tabs in a StatefulShellRoute (each keeps its own stack and scroll
/// position). Search and Company sit on the root navigator, so they open
/// full screen on top of any tab. Always reach them with `push`, never `go`:
/// push keeps the screen underneath alive, which is what lets Search keep its
/// query when you come back from a company.
GoRouter buildRouter({String initialLocation = Routes.home}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.watchlist, builder: (_, _) => const WatchlistScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.alerts, builder: (_, _) => const AlertsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.profile, builder: (_, _) => const ProfilePlaceholder()),
          ]),
        ],
      ),
      GoRoute(
        path: Routes.search,
        parentNavigatorKey: rootKey,
        builder: (_, _) => const SearchScreen(),
      ),
      GoRoute(
        path: '/company/:symbol',
        parentNavigatorKey: rootKey,
        builder: (_, state) => CompanyScreen(symbol: state.pathParameters['symbol']!),
      ),
      GoRoute(
        path: Routes.gallery,
        parentNavigatorKey: rootKey,
        builder: (_, _) => const GalleryScreen(),
      ),
    ],
  );
}
