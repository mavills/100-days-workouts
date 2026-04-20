import 'package:flutter/material.dart';

class InkTick extends StatefulWidget {
  final Color color;
  final double size;

  const InkTick({super.key, required this.color, this.size = 100});

  @override
  State<InkTick> createState() => _InkTickState();
}

class _InkTickState extends State<InkTick>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (_, __) => CustomPaint(
        size: Size(widget.size, widget.size * 0.67),
        painter: _InkTickPainter(
          color: widget.color,
          progress: _progress.value,
        ),
      ),
    );
  }
}

class _InkTickPainter extends CustomPainter {
  final Color color;
  final double progress;
  _InkTickPainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0.04 * w, 0.55 * h)
      ..quadraticBezierTo(0.2 * w, 0.65 * h, 0.32 * w, 0.78 * h)
      ..quadraticBezierTo(0.4 * w, 0.85 * h, 0.47 * w, 0.74 * h)
      ..quadraticBezierTo(0.68 * w, 0.32 * h, 0.95 * w, 0.1 * h);

    final metrics = path.computeMetrics().first;
    final extracted = metrics.extractPath(0, metrics.length * progress);

    final paint = Paint()
      ..color = color.withOpacity(0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(extracted, paint);
  }

  @override
  bool shouldRepaint(_InkTickPainter old) =>
      old.progress != progress || old.color != color;
}
