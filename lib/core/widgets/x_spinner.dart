import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Small loading spinner: a fixed 270° arc turning over a faint full ring.
/// (Material's indeterminate indicator shrinks to a dot-sized arc every cycle,
/// which reads as a dot at button size.) With "reduce motion" it holds still.
class XSpinner extends StatefulWidget {
  const XSpinner({super.key, required this.color, this.size = 20, this.stroke = 2.5});
  final Color color;
  final double size;
  final double stroke;

  @override
  State<XSpinner> createState() => _XSpinnerState();
}

class _XSpinnerState extends State<XSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading',
        child: RotationTransition(
          turns: _c,
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: _ArcPainter(widget.color, widget.stroke),
          ),
        ),
      );
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.color, this.stroke);
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, p..color = color.withValues(alpha: 0.25));
    canvas.drawArc(rect, -math.pi / 2, math.pi * 1.5, false, p..color = color);
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.color != color || old.stroke != stroke;
}
