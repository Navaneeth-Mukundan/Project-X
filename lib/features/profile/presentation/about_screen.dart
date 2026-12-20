import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/config/app_links.dart';
import '../../../core/router/nav.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/app_version.dart';
import '../../../core/utils/external_actions.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/profile_copy.dart';

/// Profile → About: how our data works, the disclaimer, legal links, version,
/// open source licenses. The widget gallery is here too, in debug builds only.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});
  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    installedVersionLabel().then((v) {
      if (mounted) setState(() => _version = v);
    });
  }

  @override
  Widget build(BuildContext context) => XPageScaffold(
        title: 'About',
        onBack: () => context.backOr(Routes.profile),
        children: [
          SettingsSection(children: [
            SettingsRow(
              icon: LucideIcons.database,
              title: 'How our data works',
              onTap: () => XBottomSheet.show(
                context,
                title: 'How our data works',
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final (head, body) in dataExplainer) ...[
                    Text(head.toUpperCase(), style: XText.overline.copyWith(color: XColors.textFaint)),
                    const SizedBox(height: XSpace.s4),
                    Text(body, style: XText.body),
                    const SizedBox(height: XSpace.s16),
                  ],
                ]),
              ),
            ),
            SettingsRow(
              icon: LucideIcons.shieldAlert,
              title: 'Disclaimer',
              onTap: () => XBottomSheet.show(context, title: 'Disclaimer', child: const Text(disclaimerText, style: XText.body)),
            ),
            SettingsRow(
              icon: LucideIcons.lock,
              title: 'Privacy policy',
              onTap: () => _open(AppLinks.privacyPolicy),
            ),
            SettingsRow(
              icon: LucideIcons.fileText,
              title: 'Terms',
              onTap: () => _open(AppLinks.terms),
            ),
            SettingsRow(
              icon: LucideIcons.scale,
              title: 'Open source licenses',
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Project X',
                applicationVersion: _version,
                useRootNavigator: true,
              ),
            ),
            SettingsRow(
              icon: LucideIcons.smartphone,
              title: 'App version',
              value: _version.isEmpty ? '…' : _version,
              chevron: false,
            ),
          ]),
          if (kDebugMode) ...[
            const SizedBox(height: XSpace.s20),
            SettingsSection(title: 'Debug builds only', children: [
              SettingsRow(
                icon: LucideIcons.layoutGrid,
                title: 'Widget gallery',
                onTap: () => context.push(Routes.gallery),
              ),
            ]),
          ],
        ],
      );

  Future<void> _open(String url) async {
    final ok = await context.read<ExternalActions>().openUrl(url);
    if (!ok && mounted) XSnack.show(context, 'We could not open that page. Try again later.');
  }
}
