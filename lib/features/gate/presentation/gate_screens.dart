import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/gate/app_gate.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';

/// Shared body for the two full-screen stops: icon, title, line, one button.
class _Stop extends StatelessWidget {
  const _Stop({required this.icon, required this.title, required this.line, required this.action, this.footer});
  final IconData icon;
  final String title, line;
  final Widget action;
  final String? footer;

  @override
  Widget build(BuildContext context) => XScaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(XSpace.s32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, size: XIcon.xl, color: XColors.info),
                const SizedBox(height: XSpace.s24),
                Text(title, textAlign: TextAlign.center, style: XText.h1),
                const SizedBox(height: XSpace.s12),
                Text(line, textAlign: TextAlign.center, style: XText.body.copyWith(color: XColors.textMuted)),
                const SizedBox(height: XSpace.s24),
                action,
                if (footer != null) ...[
                  const SizedBox(height: XSpace.s16),
                  Text(footer!, textAlign: TextAlign.center, style: XText.caption.copyWith(color: XColors.textFaint)),
                ],
              ]),
            ),
          ),
        ),
      );
}

/// Installed version is below `min_app_version`.
class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gate = context.watch<AppGate>();
    return _Stop(
      icon: LucideIcons.download,
      title: 'A new version is ready',
      line: 'Update Project X to keep going. Your watchlist and alerts stay as they are.',
      action: XButton(
        label: 'Update',
        onPressed: gate.storeUrl.isEmpty ? null : () => launchUrl(Uri.parse(gate.storeUrl), mode: LaunchMode.externalApplication),
      ),
    );
  }
}

/// `maintenance_mode` is on.
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gate = context.watch<AppGate>();
    final at = gate.fetchedAt;
    return _Stop(
      icon: LucideIcons.wrench,
      title: 'Back in a few minutes',
      line: gate.maintenanceMessage.isEmpty ? 'We are making Project X better. Please check back shortly.' : gate.maintenanceMessage,
      action: XButton(label: 'Try again', kind: XButtonKind.secondary, onPressed: gate.refresh),
      footer: at == null ? null : 'Last updated ${formatTimeIst(at)}',
    );
  }
}
