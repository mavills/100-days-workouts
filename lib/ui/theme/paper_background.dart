import 'package:flutter/material.dart';
import 'package:workout_tracker/ui/theme/paper_theme.dart';

class PaperBackground extends StatelessWidget {
  final Widget child;
  const PaperBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = PaperTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.4, -1.0),
          radius: 1.2,
          colors: [c.paperDeep, c.paper],
          stops: const [0.0, 0.7],
        ),
      ),
      child: CustomPaint(
        painter: _DottedRulePainter(c.ruleLine),
        child: child,
      ),
    );
  }
}

class _DottedRulePainter extends CustomPainter {
  final Color color;
  _DottedRulePainter(this.color);

  static const double _spacing = 18;
  static const double _dotRadius = 0.9;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (double y = 6; y < size.height; y += _spacing) {
      for (double x = 0; x < size.width; x += _spacing) {
        canvas.drawCircle(Offset(x, y), _dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DottedRulePainter old) => old.color != color;
}
