import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// Pill-shaped choice row: Active · History, My order · Biggest move · A–Z.
/// Segments size to their label and wrap on narrow screens or large text.
class XSegmented<T> extends StatelessWidget {
  const XSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (final e in options.entries)
          Semantics(
            button: true,
            selected: e.key == selected,
            label: e.value,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(e.key),
              // No `alignment` here: that would stretch the pill to full width.
              child: AnimatedContainer(
                duration: XMotion.press,
                constraints: const BoxConstraints(minHeight: XSpace.minTouch),
                padding: const EdgeInsets.symmetric(horizontal: XSpace.s16, vertical: XSpace.s12),
                decoration: BoxDecoration(
                  color: e.key == selected ? XColors.surface3 : XColors.surface,
                  borderRadius: BorderRadius.circular(XRadius.chip),
                ),
                child: Text(e.value,
                    style: XText.label.copyWith(
                      color: e.key == selected ? XColors.text : XColors.textMuted,
                      fontWeight: FontWeight.w600,
                    )),
              ),
            ),
          ),
      ]);
}
