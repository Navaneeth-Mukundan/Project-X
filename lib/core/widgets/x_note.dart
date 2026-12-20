import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'x_text_button.dart';

/// A short heads-up with a clock/info icon ("Prices are delayed 15 min…").
/// With [actionLabel] it also shows a text action on its own line.
class XNote extends StatelessWidget {
  const XNote({
    super.key,
    required this.text,
    this.icon = LucideIcons.clock,
    this.actionLabel,
    this.onAction,
    this.color = XColors.surface2,
  });

  final String text;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(XSpace.s12),
        decoration: BoxDecoration(color: color, borderRadius: XRadius.buttonR),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: XIcon.sm, color: XColors.info),
            const SizedBox(width: XSpace.s10),
            Expanded(child: Text(text, style: XText.label.copyWith(color: XColors.textSecondary))),
          ]),
          if (actionLabel != null && onAction != null)
            Align(alignment: Alignment.centerRight, child: XTextButton(label: actionLabel!, onTap: onAction!)),
        ]),
      );
}
