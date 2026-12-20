import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/router/nav.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/chart.dart';
import '../../../shared/models/settings.dart';
import '../../../shared/stores/settings_store.dart';

/// Profile → Preferences: default chart range and how big money is written.
class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<SettingsStore>();
    final p = store.preferences;
    return XPageScaffold(
      title: 'Preferences',
      onBack: () => context.backOr(Routes.profile),
      children: [
        Text('Chart range when a company opens', style: XText.label.copyWith(color: XColors.textMuted)),
        const SizedBox(height: XSpace.s8),
        XSegmented<ChartRange>(
          options: {for (final r in ChartRange.values) r: r.label},
          selected: p.chartRange,
          onChanged: (r) => store.setPreferences(p.copyWith(chartRange: r)),
        ),
        const SizedBox(height: XSpace.s24),
        Text('Big numbers', style: XText.label.copyWith(color: XColors.textMuted)),
        const SizedBox(height: XSpace.s8),
        XSegmented<NumberFormatPref>(
          options: {for (final f in NumberFormatPref.values) f: f.label},
          selected: p.numberFormat,
          onChanged: (f) => store.setPreferences(p.copyWith(numberFormat: f)),
        ),
        const SizedBox(height: XSpace.s8),
        Text(
          p.numberFormat == NumberFormatPref.crore
              ? 'Shown like ₹7,20,000 Cr.'
              : 'Shown like ₹7.2 Lakh Cr once a number passes 1 lakh crore.',
          style: XText.label,
        ),
      ],
    );
  }
}
