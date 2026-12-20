import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/auth/auth_service.dart';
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
              Icon(icon, size: XIcon.lg, color: XColors.textMuted),
              const SizedBox(height: XSpace.s12),
              Text(title, style: XText.h2),
              const SizedBox(height: XSpace.s6),
              Text(line, textAlign: TextAlign.center, style: XText.body),
              for (final w in extra) ...[const SizedBox(height: XSpace.s12), w],
            ]),
          ),
        ),
      );
}

class ProfilePlaceholder extends StatelessWidget {
  const ProfilePlaceholder({super.key});
  @override
  Widget build(BuildContext context) => _Placeholder(
        icon: LucideIcons.user,
        title: 'Profile',
        line: 'Account and settings arrive in step 6.',
        extra: [
          Builder(builder: (ctx) {
            final user = ctx.watch<AuthService>().user;
            return user == null ? const SizedBox.shrink() : Text(user.email, style: XText.label);
          }),
          Builder(
            builder: (ctx) => XButton(
              label: 'Log out',
              kind: XButtonKind.danger,
              onPressed: () => ctx.read<AuthService>().signOut(),
            ),
          ),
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
