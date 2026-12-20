import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../shared/models/status.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// Colored pill from a [Status]; always has text, never color-only.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status, this.text});
  final Status status;
  final String? text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: XSpace.s10, vertical: XSpace.s4),
        decoration: BoxDecoration(color: status.bg, borderRadius: XRadius.pillR),
        child: Text(text ?? status.word,
            style: XText.caption.copyWith(color: status.fg, fontWeight: FontWeight.w600)),
      );
}

/// ✓ / ! / ✕ in a 32 circle.
class StatusIcon extends StatelessWidget {
  const StatusIcon({super.key, required this.status});
  final Status status;

  @override
  Widget build(BuildContext context) {
    final icon = switch (status) {
      Status.good => LucideIcons.check,
      Status.watch => LucideIcons.triangleAlert,
      Status.bad => LucideIcons.x,
      Status.neutral => LucideIcons.minus,
    };
    return Semantics(
      label: status.word,
      child: Container(
        width: 32, height: 32,
        decoration: BoxDecoration(color: status.bg, shape: BoxShape.circle),
        child: Icon(icon, size: 16, color: status.fg),
      ),
    );
  }
}

/// ▲ 1.24% green / ▼ red / neutral grey. Arrow + sign, never color-only.
class PriceChange extends StatelessWidget {
  const PriceChange({super.key, required this.pct, this.style});
  final double? pct;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final p = pct;
    final (arrow, color) = p == null || p == 0
        ? ('–', XColors.textMuted)
        : p > 0
            ? ('▲', XColors.good)
            : ('▼', XColors.bad);
    final text = p == null ? '—' : '${p.abs().toStringAsFixed(2)}%';
    return Text('$arrow $text',
        style: (style ?? XText.label).copyWith(
          color: color, fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ));
  }
}
