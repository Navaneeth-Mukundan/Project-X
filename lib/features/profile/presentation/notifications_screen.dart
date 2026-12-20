import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/push/push_coordinator.dart';
import '../../../core/push/push_service.dart';
import '../../../core/router/nav.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/settings.dart';
import '../../../shared/stores/settings_store.dart';

const _defaultFrom = TimeOfDay(hour: 22, minute: 0);
const _defaultTo = TimeOfDay(hour: 7, minute: 0);

/// Profile → Notifications: one switch per kind of push, and quiet hours.
/// Saved on the phone at once and sent to the account (`PATCH /me`).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<SettingsStore>();
    final push = context.watch<PushCoordinator>();
    final verified = context.watch<AuthService>().user?.emailVerified ?? true;
    final n = store.notifications;

    void update(NotificationPrefs p) => store.setNotifications(p);

    return XPageScaffold(
      title: 'Notifications',
      line: 'Pick what we send. Alerts can be up to 15 minutes late because prices are delayed.',
      onBack: () => context.backOr(Routes.profile),
      children: [
        if (!push.enabled) ...[
          XNote(
            icon: LucideIcons.bellOff,
            text: push.permission == PushPermission.denied
                ? 'Notifications are off for Project X on this phone. Turn them on in your phone settings, or try allowing them here.'
                : 'Allow notifications to hear about your alerts and red flags.',
            actionLabel: 'Allow notifications',
            onAction: push.requestPermission,
          ),
          const SizedBox(height: XSpace.s16),
        ],
        if (!verified) ...[
          const XNote(
            icon: LucideIcons.mail,
            text: 'Alerts and notifications need a verified email. Check your inbox for the link.',
          ),
          const SizedBox(height: XSpace.s16),
        ],
        SettingsSection(title: 'What we send', children: [
          _toggle('Price alerts', 'When a price crosses a level you set', n.priceAlerts,
              (v) => update(n.copyWith(priceAlerts: v))),
          _toggle('Red flags', 'A new red flag on a stock in your watchlist', n.redFlags,
              (v) => update(n.copyWith(redFlags: v))),
          _toggle('Results out', 'When a company you follow files quarterly results', n.results,
              (v) => update(n.copyWith(results: v))),
          _toggle('Updates', 'News about Project X. At most 3 a week', n.updates,
              (v) => update(n.copyWith(updates: v))),
        ]),
        const SizedBox(height: XSpace.s20),
        SettingsSection(title: 'Quiet hours', children: [
          SettingsRow(
            icon: LucideIcons.moon,
            title: 'Quiet hours',
            subtitle: n.quietOn
                ? 'No pushes from ${formatClock(n.quietFrom!)} to ${formatClock(n.quietTo!)} (IST)'
                : 'Off. Pushes can arrive any time',
            chevron: false,
            trailing: XSwitch(
              value: n.quietOn,
              semanticLabel: 'Quiet hours',
              onChanged: (on) => update(
                on ? n.copyWith(quietFrom: _defaultFrom, quietTo: _defaultTo) : n.copyWith(clearQuiet: true),
              ),
            ),
            onTap: () => update(
              n.quietOn ? n.copyWith(clearQuiet: true) : n.copyWith(quietFrom: _defaultFrom, quietTo: _defaultTo),
            ),
          ),
          if (n.quietOn) ...[
            SettingsRow(
              title: 'From',
              value: formatClock(n.quietFrom!),
              onTap: () async {
                final t = await showTimePicker(context: context, initialTime: n.quietFrom!);
                if (t != null) update(n.copyWith(quietFrom: t));
              },
            ),
            SettingsRow(
              title: 'To',
              value: formatClock(n.quietTo!),
              onTap: () async {
                final t = await showTimePicker(context: context, initialTime: n.quietTo!);
                if (t != null) update(n.copyWith(quietTo: t));
              },
            ),
          ],
        ]),
      ],
    );
  }

  Widget _toggle(String title, String subtitle, bool value, ValueChanged<bool> onChanged) => SettingsRow(
        title: title,
        subtitle: subtitle,
        chevron: false,
        trailing: XSwitch(value: value, onChanged: onChanged, semanticLabel: title),
        onTap: () => onChanged(!value),
      );
}
