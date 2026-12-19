import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../shared/models/chart.dart';
import '../../shared/models/status.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

/// Line chart, colored by period change, drag to scrub (tooltip: price + date).
class XLineChart extends StatelessWidget {
  const XLineChart({super.key, required this.points, this.status = Status.good, this.height = 220});
  final List<ChartPoint> points;
  final Status status;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) return SizedBox(height: height);
    final color = status == Status.neutral ? XColors.accentBlue : status.fg;
    final ys = points.map((p) => p.c);
    final lo = ys.reduce((a, b) => a < b ? a : b);
    final hi = ys.reduce((a, b) => a > b ? a : b);
    final pad = (hi - lo) * 0.1 + 0.0001;
    return SizedBox(
      height: height,
      child: LineChart(
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
        LineChartData(
          minY: lo - pad, maxY: hi + pad,
          gridData: FlGridData(
            drawVerticalLine: false, horizontalInterval: (hi - lo + 2 * pad) / 4,
            getDrawingHorizontalLine: (_) => const FlLine(color: XColors.border, strokeWidth: 1),
          ),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            handleBuiltInTouches: true,
            getTouchedSpotIndicator: (bar, indexes) => [
              for (final _ in indexes)
                TouchedSpotIndicatorData(
                  FlLine(color: XColors.textFaint, strokeWidth: 1, dashArray: [4, 4]),
                  FlDotData(getDotPainter: (a, b, c, d) =>
                      FlDotCirclePainter(radius: 5, color: color, strokeWidth: 2, strokeColor: XColors.surface)),
                ),
            ],
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => XColors.surface3,
              getTooltipItems: (spots) => [
                for (final s in spots)
                  LineTooltipItem(
                    '₹${points[s.spotIndex].c.toStringAsFixed(2)}\n',
                    XText.label.copyWith(color: XColors.text, fontWeight: FontWeight.w600),
                    children: [
                      TextSpan(text: _date(points[s.spotIndex].t), style: XText.caption),
                    ],
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [for (var i = 0; i < points.length; i++) FlSpot(i.toDouble(), points[i].c)],
              isCurved: true, curveSmoothness: 0.15, preventCurveOverShooting: true,
              color: color, barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [color.withValues(alpha: 0.18), color.withValues(alpha: 0)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  String _date(DateTime t) {
    final d = t.toUtc().add(const Duration(hours: 5, minutes: 30));
    return '${d.day} ${_m[d.month - 1]} ${d.year}';
  }
}
