import 'package:flutter/material.dart';
import '../../core/theme/spacing.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class XNavItem {
  const XNavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// Bottom navigation: navBg, one stroke icon + label per tab. Selected is
/// full-white, others muted (never color alone: the label stays).
class XBottomNav extends StatelessWidget {
  const XBottomNav({super.key, required this.items, required this.index, required this.onTap});
  final List<XNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: XColors.navBg,
          border: Border(top: BorderSide(color: XColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Row(children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == index,
                  label: items[i].label,
                  child: InkResponse(
                    onTap: () => onTap(i),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 64),
                      child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(items[i].icon,
                            size: 22, color: i == index ? XColors.text : XColors.textMuted),
                        const SizedBox(height: XSpace.s4),
                        Text(items[i].label,
                            maxLines: 1,
                            style: XText.caption.copyWith(
                              color: i == index ? XColors.text : XColors.textMuted,
                              fontWeight: i == index ? FontWeight.w600 : FontWeight.w500,
                            )),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
}
