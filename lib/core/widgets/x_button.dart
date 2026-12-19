import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'x_spinner.dart';

enum XButtonKind { primary, secondary, ghost, danger }

class XButton extends StatelessWidget {
  const XButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = XButtonKind.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final XButtonKind kind;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    final (bg, fg, side) = disabled
        ? (XColors.surface2, XColors.textFaint, BorderSide.none)
        : switch (kind) {
            XButtonKind.primary => (XColors.text, XColors.bg, BorderSide.none),
            XButtonKind.secondary => (XColors.surface2, XColors.text, BorderSide.none),
            XButtonKind.ghost => (Colors.transparent, XColors.textSecondary, const BorderSide(color: XColors.surface3)),
            XButtonKind.danger => (XColors.badBg, XColors.bad, BorderSide.none),
          };
    final enabled = onPressed != null && !loading;
    return SizedBox(
        height: 52,
        width: expand ? double.infinity : null,
        child: TextButton(
          onPressed: enabled ? onPressed : null,
          style: TextButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            disabledForegroundColor: fg,
            disabledBackgroundColor: bg,
            padding: const EdgeInsets.symmetric(horizontal: XSpace.s20),
            shape: RoundedRectangleBorder(borderRadius: XRadius.buttonR, side: side),
          ),
          child: loading
              ? XSpinner(color: fg)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                    Flexible(
                      child: Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: XText.bodyL.copyWith(color: fg, fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
        ),
    );
  }
}

/// 44×44 round icon button on surface.
class XIconButton extends StatelessWidget {
  const XIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.color = XColors.text,
    this.background = XColors.surface,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: semanticLabel,
        child: Material(
          color: background,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: XSpace.minTouch, height: XSpace.minTouch,
              child: Icon(icon, size: 20, color: color),
            ),
          ),
        ),
      );
}
