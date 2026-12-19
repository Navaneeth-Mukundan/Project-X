import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// 52h, surface2. With [onTap] it's a read-only launcher (Home); otherwise a field.
class XSearchBar extends StatelessWidget {
  const XSearchBar({
    super.key,
    this.hint = 'Search stocks, e.g. INFY',
    this.onTap,
    this.controller,
    this.onChanged,
    this.autofocus = false,
  });

  final String hint;
  final VoidCallback? onTap;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final bar = Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: XSpace.s16),
      decoration: BoxDecoration(color: XColors.surface2, borderRadius: XRadius.buttonR),
      child: Row(
        children: [
          const Icon(LucideIcons.search, size: 20, color: XColors.textMuted),
          const SizedBox(width: XSpace.s12),
          Expanded(
            child: onTap != null
                ? Text(hint, style: XText.body.copyWith(color: XColors.textMuted))
                : TextField(
                    controller: controller,
                    onChanged: onChanged,
                    autofocus: autofocus,
                    style: XText.body.copyWith(color: XColors.text),
                    cursorColor: XColors.info,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isCollapsed: true,
                      hintText: hint,
                      hintStyle: XText.body.copyWith(color: XColors.textMuted),
                    ),
                  ),
          ),
        ],
      ),
    );
    if (onTap == null) return bar;
    return Semantics(button: true, label: 'Search', child: GestureDetector(onTap: onTap, child: bar));
  }
}
