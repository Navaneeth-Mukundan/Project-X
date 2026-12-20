import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/auth/session_service.dart';
import '../../../core/config/app_links.dart';
import '../../../core/gate/app_gate.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/external_actions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';

/// M10 (tab 4): who you are, then every setting one tap away.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final session = context.watch<SessionService>();
    final user = auth.user;
    final since = session.me?.createdAt ?? user?.createdAt;
    return XScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(XSpace.screenPad, XSpace.s12, XSpace.screenPad, XSpace.s32),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const ScreenHeader(title: 'Profile'),
          const SizedBox(height: XSpace.s16),
          XCard(
            child: Row(children: [
              XAvatar(name: user?.name ?? ''),
              const SizedBox(width: XSpace.s16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(user?.name ?? '', style: XText.h2, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(user?.email ?? '', style: XText.body, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (since != null) Text('Member since ${formatMonthYear(since)}', style: XText.caption),
                ]),
              ),
            ]),
          ),
          if (user != null && !user.emailVerified) ...[
            const SizedBox(height: XSpace.s12),
            const XNote(
              icon: LucideIcons.mail,
              text: 'Verify your email to get alerts and notifications. You can still browse without it.',
            ),
          ],
          const SizedBox(height: XSpace.s24),
          SettingsSection(title: 'Account', children: [
            SettingsRow(
              icon: LucideIcons.user,
              title: 'Account',
              subtitle: 'Name, sign-in method, password',
              onTap: () => context.push(Routes.profileAccount),
            ),
            SettingsRow(
              icon: LucideIcons.bell,
              title: 'Notifications',
              subtitle: 'What we send, and quiet hours',
              onTap: () => context.push(Routes.profileNotifications),
            ),
            SettingsRow(
              icon: LucideIcons.slidersHorizontal,
              title: 'Preferences',
              subtitle: 'Chart range, number format',
              onTap: () => context.push(Routes.profilePreferences),
            ),
          ]),
          const SizedBox(height: XSpace.s20),
          SettingsSection(title: 'Help and about', children: [
            SettingsRow(
              icon: LucideIcons.circleQuestionMark,
              title: 'Help',
              subtitle: 'FAQ, glossary, contact us',
              onTap: () => context.push(Routes.profileHelp),
            ),
            SettingsRow(
              icon: LucideIcons.info,
              title: 'About',
              subtitle: 'How our data works, legal, version',
              onTap: () => context.push(Routes.profileAbout),
            ),
            SettingsRow(
              icon: LucideIcons.star,
              title: 'Rate the app',
              onTap: () => _rate(context),
            ),
            SettingsRow(
              icon: LucideIcons.share2,
              title: 'Share the app',
              onTap: () => _share(context),
            ),
          ]),
          const SizedBox(height: XSpace.s20),
          SettingsSection(children: [
            SettingsRow(
              icon: LucideIcons.logOut,
              title: 'Log out',
              chevron: false,
              onTap: () => _confirmLogOut(context),
            ),
            SettingsRow(
              icon: LucideIcons.trash2,
              title: 'Delete account',
              danger: true,
              onTap: () => context.push(Routes.profileDelete),
            ),
          ]),
        ]),
      ),
    );
  }

  Future<void> _rate(BuildContext context) async {
    final store = context.read<AppGate>().storeUrl;
    final ok = await context.read<ExternalActions>().openUrl(store.isEmpty ? AppLinks.playStore : store);
    if (!ok && context.mounted) XSnack.show(context, 'We could not open the store. Try again later.');
  }

  Future<void> _share(BuildContext context) async {
    final store = context.read<AppGate>().storeUrl;
    await context.read<ExternalActions>().share(
          'Project X explains Indian stocks in plain words, with the source and time on every number. '
          '${store.isEmpty ? AppLinks.playStore : store}',
        );
  }

  Future<void> _confirmLogOut(BuildContext context) async {
    final session = context.read<SessionService>();
    final yes = await XBottomSheet.show<bool>(
      context,
      title: 'Log out?',
      child: Builder(
        builder: (sheet) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text(
            'You will need to log in again. Your watchlist, alerts and saved data on this phone are cleared, '
            'and this phone stops getting notifications.',
            style: XText.body,
          ),
          const SizedBox(height: XSpace.s20),
          XButton(label: 'Log out', kind: XButtonKind.danger, onPressed: () => Navigator.of(sheet).pop(true)),
          const SizedBox(height: XSpace.s8),
          XButton(label: 'Cancel', kind: XButtonKind.ghost, onPressed: () => Navigator.of(sheet).pop(false)),
        ]),
      ),
    );
    if (yes == true) await session.logOut();
  }
}
