import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/widgets/widgets.dart';

const _tabs = [
  XNavItem(LucideIcons.house, 'Home'),
  XNavItem(LucideIcons.star, 'Watchlist'),
  XNavItem(LucideIcons.bell, 'Alerts'),
  XNavItem(LucideIcons.user, 'Profile'),
];

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => XScaffold(
        body: shell,
        bottom: XBottomNav(
          items: _tabs,
          index: shell.currentIndex,
          // Tapping the active tab pops it back to its first screen.
          onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        ),
      );
}
