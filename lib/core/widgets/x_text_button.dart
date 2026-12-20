import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// Plain text action ("Change", "Got it"). 44 px touch target.
class XTextButton extends StatelessWidget {
  const XTextButton({super.key, required this.label, required this.onTap, this.color = XColors.info});
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: XSpace.minTouch, minWidth: XSpace.minTouch),
            child: Center(widthFactor: 1, child: Text(label, style: XText.label.copyWith(color: color))),
          ),
        ),
      );
}
