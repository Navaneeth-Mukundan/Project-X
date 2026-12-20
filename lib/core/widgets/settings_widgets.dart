import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'x_card.dart';

/// A labelled group of [SettingsRow]s on one card, with hairlines between.
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, this.title, required this.children});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(left: XSpace.s4, bottom: XSpace.s8),
            child: Text(title!.toUpperCase(), style: XText.overline.copyWith(color: XColors.textFaint)),
          ),
        XCard(
          padding: const EdgeInsets.symmetric(horizontal: XSpace.s16),
          child: Column(children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const Divider(height: 1, thickness: 1, color: XColors.surface3),
              children[i],
            ],
          ]),
        ),
      ]);
}

/// One line in a settings list: icon, title, optional small line under it,
/// and on the right a value, a switch, or a chevron. At least 52 px tall.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.danger = false,
    this.chevron = true,
  });

  final String title;
  final IconData? icon;
  final String? subtitle;

  /// Short text on the right ("Google", "1Y").
  final String? value;

  /// Replaces the chevron (a switch, a spinner).
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  /// Show the ">" when the row opens something.
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final color = danger ? XColors.bad : XColors.text;
    return Semantics(
      button: onTap != null,
      label: [title, ?value, ?subtitle].join(', '),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: XRadius.buttonR,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: XSpace.minTouch + XSpace.s8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: XSpace.s10),
            child: Row(children: [
              if (icon != null) ...[
                Icon(icon, size: XIcon.md, color: danger ? XColors.bad : XColors.textMuted),
                const SizedBox(width: XSpace.s12),
              ],
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: XText.body.copyWith(color: color)),
                  if (subtitle != null)
                    Text(subtitle!, style: XText.label.copyWith(color: XColors.textMuted)),
                ]),
              ),
              if (value != null) ...[
                const SizedBox(width: XSpace.s8),
                Flexible(
                  child: Text(value!,
                      overflow: TextOverflow.ellipsis,
                      style: XText.label.copyWith(color: XColors.textMuted)),
                ),
              ],
              if (trailing != null) ...[const SizedBox(width: XSpace.s8), trailing!]
              else if (onTap != null && chevron) ...[
                const SizedBox(width: XSpace.s8),
                const Icon(LucideIcons.chevronRight, size: XIcon.md, color: XColors.textFaint),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

/// The app's on/off switch.
class XSwitch extends StatelessWidget {
  const XSwitch({super.key, required this.value, required this.onChanged, this.semanticLabel});
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
        label: semanticLabel,
        toggled: value,
        child: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: XColors.bg,
          activeTrackColor: XColors.info,
          inactiveThumbColor: XColors.textMuted,
          inactiveTrackColor: XColors.surface3,
          trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
      );
}

/// Round avatar with initials ("Sam Patel" → "SP").
class XAvatar extends StatelessWidget {
  const XAvatar({super.key, required this.name, this.size = XIcon.xl + XSpace.s16});
  final String name;
  final double size;

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: XColors.surface3, shape: BoxShape.circle),
        child: ExcludeSemantics(child: Text(initials(name), style: XText.h2)),
      );
}
