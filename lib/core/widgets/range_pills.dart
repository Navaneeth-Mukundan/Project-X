import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

class RangePills extends StatelessWidget {
  const RangePills({
    super.key,
    required this.selected,
    required this.onChanged,
    this.ranges = const ['1D', '1W', '1M', '1Y', '5Y'],
  });
  final String selected;
  final ValueChanged<String> onChanged;
  final List<String> ranges;

  @override
  Widget build(BuildContext context) => Row(children: [
        for (final r in ranges)
          Expanded(
            child: Semantics(
              button: true, selected: r == selected, label: 'Range $r',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(r),
                child: SizedBox(
                  height: XSpace.minTouch,
                  child: Center(
                    child: AnimatedContainer(
                      duration: XMotion.press,
                      padding: const EdgeInsets.symmetric(horizontal: XSpace.s14, vertical: XSpace.s6),
                      decoration: BoxDecoration(
                        color: r == selected ? XColors.surface2 : Colors.transparent,
                        borderRadius: BorderRadius.circular(XRadius.chip),
                      ),
                      child: Text(r,
                          style: XText.caption.copyWith(
                            color: r == selected ? XColors.text : XColors.textMuted,
                            fontWeight: FontWeight.w600,
                          )),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ]);
}
