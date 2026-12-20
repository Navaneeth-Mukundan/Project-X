import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../shared/models/metric.dart';
import '../../shared/models/settings.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../utils/formatters.dart';
import '../theme/spacing.dart';

/// Hands the "₹ Cr / ₹ Lakh Cr" choice down to every [MetricText].
class NumberFormatScope extends InheritedWidget {
  const NumberFormatScope({super.key, required this.pref, required super.child});
  final NumberFormatPref pref;

  static NumberFormatPref of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NumberFormatScope>()?.pref ?? NumberFormatPref.crore;

  @override
  bool updateShouldNotify(NumberFormatScope old) => pref != old.pref;
}

/// Renders a [Metric]'s display string with tabular figures. Null value → "—".
class MetricText extends StatelessWidget {
  const MetricText(this.metric, {super.key, this.style = XText.number, this.color});
  final Metric metric;
  final TextStyle style;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = metricDisplay(metric, NumberFormatScope.of(context));
    return AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        // Default layout centers; numbers must stay left-aligned.
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.centerLeft,
          children: [...previous, ?current],
        ),
        child: Text(
          text,
          key: ValueKey(text),
          style: style.copyWith(color: color, fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      );
  }
}

/// "NSE · Updated 3:45 PM" in faint text. Tap → "How our data works".
class SourceLine extends StatelessWidget {
  const SourceLine({super.key, required this.source, required this.asOf, this.basis, this.onTap});
  final String source;
  final DateTime asOf;
  final String? basis;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final parts = [source, ?basis, 'Updated ${formatTimeIst(asOf)}'];
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Text(parts.join(' · '), style: XText.caption),
    );
  }
}

/// Amber "Last updated 2h ago" bar for stale (cached) data.
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.asOf});
  final DateTime asOf;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: XSpace.s16, vertical: XSpace.s10),
        color: XColors.watchBg,
        child: Row(children: [
          const Icon(LucideIcons.clock, size: 16, color: XColors.watch),
          const SizedBox(width: XSpace.s8),
          Text('Last updated ${timeAgo(asOf)}',
              style: XText.label.copyWith(color: XColors.watch)),
        ]),
      );
}
