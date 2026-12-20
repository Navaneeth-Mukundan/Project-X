import 'package:flutter/material.dart';
import '../../shared/models/metric.dart';
import '../../shared/models/status.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'metric_widgets.dart';
import 'status_widgets.dart';
import 'x_card.dart';

/// One health card: label + status icon, number, visual, one plain line.
/// Has a minimum height but grows with its content, so large text sizes
/// never clip. Put tiles in a [HealthGrid] so each row is equal height.
class HealthCardTile extends StatelessWidget {
  const HealthCardTile({
    super.key,
    required this.title,
    required this.status,
    required this.metric,
    required this.say,
    this.visual,
    this.onTap,
  });

  static const minHeight = 176.0;

  final String title;
  final Status status;
  final Metric metric;
  final String say;
  final Widget? visual;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Reserve two lines for `say` so visuals line up across cards in a row.
    final twoLines = MediaQuery.textScalerOf(context).scale(12 * 1.4 * 2);
    return XCard(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: minHeight - 2 * XSpace.s16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Padding(
                  padding: const EdgeInsets.only(top: XSpace.s6),
                  child: Text(title, style: XText.label),
                )),
                const SizedBox(width: XSpace.s8),
                StatusIcon(status: status),
              ]),
              const SizedBox(height: XSpace.s4),
              FittedBox(
                fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: MetricText(metric),
              ),
            ]),
            const SizedBox(height: XSpace.s12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (visual != null) ...[visual!, const SizedBox(height: XSpace.s10)],
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: twoLines),
                child: Text(say, style: XText.caption.copyWith(color: XColors.textSecondary)),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

/// 2-column grid whose rows are as tall as their tallest tile.
class HealthGrid extends StatelessWidget {
  const HealthGrid({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: XSpace.cardGap));
      rows.add(IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: children[i]),
          const SizedBox(width: XSpace.cardGap),
          Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox.shrink()),
        ]),
      ));
    }
    return Column(children: rows);
  }
}
