import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';

/// Compact pill on surface2 that hugs its content (symbol chips, shortcuts).
/// Keeps a 44 px touch height. No `alignment` on the box: that would stretch
/// it to full width.
class XChip extends StatelessWidget {
  const XChip({super.key, required this.child, required this.onTap, this.semanticLabel});
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: semanticLabel,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            constraints: const BoxConstraints(minHeight: XSpace.minTouch),
            padding: const EdgeInsets.symmetric(horizontal: XSpace.s14, vertical: XSpace.s10),
            decoration: BoxDecoration(color: XColors.surface2, borderRadius: XRadius.chipR),
            child: Row(mainAxisSize: MainAxisSize.min, children: [child]),
          ),
        ),
      );
}
