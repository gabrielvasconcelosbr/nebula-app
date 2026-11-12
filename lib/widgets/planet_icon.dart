import 'dart:math' as math;
import 'package:flutter/material.dart';

class PlanetIcon extends StatelessWidget {
  final double size;
  final Color color;

  const PlanetIcon({super.key, required this.size, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PlanetPainter(color: color)),
    );
  }
}

class _PlanetPainter extends CustomPainter {
  final Color color;

  _PlanetPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.width;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, side * 0.075)
      ..strokeCap = StrokeCap.round;

    final center = Offset(side * 0.5, side * 0.58);

    canvas.drawCircle(center, side * 0.22, paint);

    for (final angle in [math.pi / 5, -math.pi / 5]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: side * 0.94,
          height: side * 0.34,
        ),
        paint,
      );
      canvas.restore();
    }

    canvas.drawCircle(Offset(side * 0.5, side * 0.1), side * 0.06, paint);
  }

  @override
  bool shouldRepaint(_PlanetPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}