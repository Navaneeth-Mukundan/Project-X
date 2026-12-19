import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';

/// Surface card, 20 radius, optional tap with 0.98 press scale.
class XCard extends StatefulWidget {
  const XCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(XSpace.s16),
    this.color = XColors.surface,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  State<XCard> createState() => _XCardState();
}

class _XCardState extends State<XCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final card = AnimatedScale(
      scale: _down && !reduce ? 0.98 : 1,
      duration: reduce ? Duration.zero : XMotion.press,
      curve: XMotion.curve,
      child: Container(
        padding: widget.padding,
        decoration: BoxDecoration(color: widget.color, borderRadius: XRadius.cardR),
        child: widget.child,
      ),
    );
    if (widget.onTap == null) return card;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: card,
    );
  }
}
