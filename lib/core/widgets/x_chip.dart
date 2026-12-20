import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';

/// Compact pill on surface2 that hugs its content (symbol chips, shortcuts).
/// Keeps a 44 px touch height. No `alignment` on the box: that would stretch
/// it to full width.
class XChip extends StatelessWidget {
  const XChip({super.key, required this.child, required this.onTap, this.semanticLabel, this.selected = false});
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  /// Picked from a set of choices: lifted background and a blue outline.
  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: semanticLabel,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            constraints: const BoxConstraints(minHeight: XSpace.minTouch),
            padding: const EdgeInsets.symmetric(horizontal: XSpace.s14, vertical: XSpace.s10),
            decoration: BoxDecoration(
              color: selected ? XColors.surface3 : XColors.surface2,
              borderRadius: XRadius.chipR,
              border: selected ? Border.all(color: XColors.info) : null,
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [child]),
          ),
        ),
      );
}
