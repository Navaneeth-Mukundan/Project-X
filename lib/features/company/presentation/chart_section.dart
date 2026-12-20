import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/chart.dart';
import 'company_controller.dart';
import '../../../core/theme/spacing.dart';

/// Chart card: line, range pills, drag to scrub. Has its own loading / error
/// handling so a chart failure never blanks the rest of the screen.
class ChartSection extends StatelessWidget {
  const ChartSection({super.key});

  static const _h = XSize.chartHeight;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ChartController>();
    final data = c.data?.data;

    return XCard(
      padding: const EdgeInsets.fromLTRB(XSpace.s8, XSpace.s16, XSpace.s8, XSpace.s4),
      child: Column(children: [
        if (data != null && data.points.length >= 2) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(XSpace.s8, 0, XSpace.s8, XSpace.s8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: PriceChange(pct: data.changePct, style: XText.label),
            ),
          ),
          XLineChart(points: data.points, status: data.status, height: _h),
        ] else
          SizedBox(height: XSize.chartCardHeight, child: _placeholder(c)),
        RangePills(
          selected: c.range.label,
          onChanged: (l) => c.select(ChartRange.fromLabel(l)),
        ),
      ]),
    );
  }

  Widget _placeholder(ChartController c) {
    if (c.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(XSpace.s8),
        child: Skeletonizer(
          effect: ShimmerEffect(baseColor: XColors.surface2, highlightColor: XColors.surface3),
          child: Bone(width: double.infinity, height: _h),
        ),
      );
    }
    final failed = c.error != null;
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(failed ? "Chart isn't available right now" : 'No price history yet', style: XText.body),
        if (failed)
          TextButton(
            onPressed: c.retry,
            child: Text('Try again', style: XText.label.copyWith(color: XColors.info)),
          ),
      ]),
    );
  }
}
