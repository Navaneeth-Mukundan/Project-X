import 'package:flutter/material.dart';
import '../../shared/models/metric.dart';
import '../../shared/models/status.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'metric_widgets.dart';
import 'status_widgets.dart';

/// One stock line, shared by Home and Watchlist.
/// Line 1: symbol + red-flag badge. Line 2: company name (always).
/// Line 3 (optional): why it moved, in the info color, one line.
/// Right: price + % change, flush right. [trailing] sits after them (drag handle).
class StockRow extends StatelessWidget {
  const StockRow({
    super.key,
    required this.symbol,
    required this.name,
    required this.price,
    required this.changePct,
    this.flags = 0,
    this.whyMovedSay,
    this.trailing,
    this.onTap,
  });

  final String symbol, name;
  final Metric? price;
  final double? changePct;
  final int flags;
  final String? whyMovedSay;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Expanded(
                flex: 3,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(symbol, style: XText.bodyL.copyWith(fontWeight: FontWeight.w600)),
                    if (flags > 0)
                      StatusPill(
                        status: flags > 1 ? Status.bad : Status.watch,
                        text: '$flags ${flags == 1 ? 'flag' : 'flags'}',
                      ),
                  ]),
                  const SizedBox(height: 2),
                  Text(name, style: XText.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (whyMovedSay != null && whyMovedSay!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(whyMovedSay!,
                          style: XText.label.copyWith(color: XColors.info),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                ]),
              ),
              const SizedBox(width: 12),
              // Not flexible: hugs its content, flush right. Capped so large
              // text shrinks the price instead of squeezing the left side.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.42),
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: price == null
                        ? Text('—', style: XText.bodyL.copyWith(fontFamily: 'SpaceGrotesk', color: XColors.textMuted))
                        : MetricText(price!, style: XText.bodyL.copyWith(fontFamily: 'SpaceGrotesk')),
                  ),
                  PriceChange(pct: changePct),
                ]),
              ),
              if (trailing != null) ...[const SizedBox(width: XSpace.s4), trailing!],
            ]),
          ),
        ),
      );
}
