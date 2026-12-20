import 'package:flutter/material.dart';
import '../../shared/models/status.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// 5 rounded bars from a 0–1 list. All bars use the status color; opacity
/// rises from 40% (oldest) to 100% (latest).
class SparkBars extends StatelessWidget {
  const SparkBars({super.key, required this.values, this.status = Status.good, this.height = 40});
  final List<double> values;
  final Status status;
  final double height;

  double _alpha(int i) => values.length < 2 ? 1.0 : 0.4 + 0.6 * i / (values.length - 1);

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++) ...[
              if (i > 0) const SizedBox(width: XSpace.s6),
              Expanded(
                child: FractionallySizedBox(
                  heightFactor: values[i].clamp(0.08, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: status.fg.withValues(alpha: _alpha(i)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}

/// 10h track. Either a fill (debt) or a dot (PE) + optional peer mark. All 0–1.
/// No LayoutBuilder on purpose: it must work inside IntrinsicHeight.
class GaugeBar extends StatelessWidget {
  const GaugeBar({super.key, required this.value, this.peerMark, this.status = Status.good, this.asDot = false});
  final double value;
  final double? peerMark;
  final Status status;
  final bool asDot;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      label: '${(v * 100).round()} percent',
      child: SizedBox(
        height: 14,
        child: Stack(alignment: Alignment.centerLeft, children: [
          Container(
            height: 10,
            decoration: BoxDecoration(color: XColors.surface3, borderRadius: BorderRadius.circular(5)),
          ),
          if (!asDot)
            FractionallySizedBox(
              widthFactor: v.clamp(0.04, 1.0),
              child: Container(
                height: 10,
                decoration: BoxDecoration(color: status.fg, borderRadius: BorderRadius.circular(5)),
              ),
            ),
          if (peerMark != null)
            Align(
              alignment: Alignment(peerMark!.clamp(0.0, 1.0) * 2 - 1, 0),
              child: Container(width: 2, height: 14, color: XColors.neutral),
            ),
          if (asDot)
            Align(
              alignment: Alignment(v * 2 - 1, 0),
              child: Container(
                width: 14, height: 14,
                decoration: BoxDecoration(
                  color: status.fg, shape: BoxShape.circle,
                  border: Border.all(color: XColors.surface, width: 2),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

/// 5 dots: did it pay a dividend each of the last 5 years.
class StreakDots extends StatelessWidget {
  const StreakDots({super.key, required this.streak, this.status = Status.good});
  final List<bool> streak;
  final Status status;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '${streak.where((e) => e).length} of ${streak.length} years paid',
        child: Row(children: [
          for (final paid in streak)
            Container(
              width: 12, height: 12,
              margin: const EdgeInsets.only(right: XSpace.s8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: paid ? status.fg : Colors.transparent,
                border: paid ? null : Border.all(color: XColors.neutral, width: 1.5),
              ),
            ),
        ]),
      );
}

class SplitSlice {
  const SplitSlice(this.label, this.pct);
  final String label;
  final double pct;
}

/// Revenue split bar + legend. First slice blue, second purple, rest neutral.
class SplitBar extends StatelessWidget {
  const SplitBar({super.key, required this.slices});
  final List<SplitSlice> slices;

  static const _colors = [XColors.accentBlue, XColors.accentPurple, XColors.neutral];
  Color _c(int i) => _colors[i.clamp(0, _colors.length - 1)];

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: SizedBox(
            height: 10,
            child: Row(children: [
              for (var i = 0; i < slices.length; i++) ...[
                if (i > 0) const SizedBox(width: XSpace.s2),
                Expanded(
                  flex: (slices[i].pct * 10).round().clamp(1, 1000),
                  child: Container(color: _c(i)),
                ),
              ],
            ]),
          ),
        ),
        const SizedBox(height: XSpace.s12),
        Wrap(spacing: 16, runSpacing: 6, children: [
          for (var i = 0; i < slices.length; i++)
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: _c(i), shape: BoxShape.circle)),
              const SizedBox(width: XSpace.s6),
              Text('${slices[i].label} ${slices[i].pct.toStringAsFixed(0)}%', style: XText.caption),
            ]),
        ]),
      ]);
}
