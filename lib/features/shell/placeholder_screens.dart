import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/router/routes.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/widgets.dart';

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon, required this.title, required this.line, this.extra = const []});
  final IconData icon;
  final String title, line;
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) => XScaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(XSpace.s32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 28, color: XColors.textMuted),
              const SizedBox(height: XSpace.s12),
              Text(title, style: XText.h2),
              const SizedBox(height: 6),
              Text(line, textAlign: TextAlign.center, style: XText.body),
              for (final w in extra) ...[const SizedBox(height: XSpace.s12), w],
            ]),
          ),
        ),
      );
}

class WatchlistPlaceholder extends StatelessWidget {
  const WatchlistPlaceholder({super.key});
  @override
  Widget build(BuildContext context) => const _Placeholder(
      icon: LucideIcons.star, title: 'Watchlist', line: 'Your starred stocks will live here. Coming in step 4.');
}

class AlertsPlaceholder extends StatelessWidget {
  const AlertsPlaceholder({super.key});
  @override
  Widget build(BuildContext context) => const _Placeholder(
      icon: LucideIcons.bell, title: 'Alerts', line: 'Price and red-flag alerts will live here. Coming in step 4.');
}

class ProfilePlaceholder extends StatelessWidget {
  const ProfilePlaceholder({super.key});
  @override
  Widget build(BuildContext context) => _Placeholder(
        icon: LucideIcons.user,
        title: 'Profile',
        line: 'Account and settings arrive in step 6.',
        extra: [
          XButton(
            label: 'Open source licenses',
            kind: XButtonKind.secondary,
            onPressed: () => showLicensePage(context: context, applicationName: 'Project X', useRootNavigator: true),
          ),
          XButton(
            label: 'Widget gallery (dev)',
            kind: XButtonKind.ghost,
            onPressed: () => context.push(Routes.gallery),
          ),
        ],
      );
}
