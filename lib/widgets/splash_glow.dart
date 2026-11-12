import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class SplashGlow extends StatelessWidget {
  const SplashGlow({super.key});

  static const double _heightFactor = 359 / 844;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * _heightFactor;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: const CustomPaint(painter: _SplashGlowPainter()),
    );
  }
}

class _SplashGlowPainter extends CustomPainter {
  const _SplashGlowPainter();

  static const double _referenceWidth = 390;
  static const double _referenceHeight = 359;
  static const double _centerX = 195;
  static const double _centerY = 330.7;
  static const double _radius = 315.8;

  static const List<Color> _colors = [
    Color(0xFF323E7C),
    Color(0xFF323E7C),
    Color(0xFF3A4589),
    Color(0xFF43509F),
    Color(0xFF5160BF),
    Color(0xFF6272D8),
    Color(0xFF7383E6),
  ];

  static const List<double> _colorStops = [
    0.0,
    0.168,
    0.335,
    0.503,
    0.67,
    0.838,
    1.0,
  ];

  static const List<double> _maskAlpha = [
    1.0,
    1.0,
    1.0,
    1.0,
    0.828,
    0.485,
    0.171,
    0.053,
    0.0,
  ];

  static const List<double> _maskStops = [
    0.0,
    0.15,
    0.3,
    0.45,
    0.6,
    0.72,
    0.84,
    0.93,
    1.0,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.scale(size.width / _referenceWidth, size.height / _referenceHeight);

    const rect = Rect.fromLTWH(0, 0, _referenceWidth, _referenceHeight);

    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(0, _referenceHeight),
          _colors,
          _colorStops,
        ),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.radial(
          const Offset(_centerX, _centerY),
          _radius,
          _maskAlpha.map((a) => Color.fromRGBO(0, 0, 0, a)).toList(),
          _maskStops,
        ),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}