import 'dart:math';
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum NebulaTitleAnimation {
  scramble,
  riseStagger,
  typewriter,
  trackingIn,
  blurIn,
  shimmer,
}

class NebulaTitle extends StatefulWidget {
  final NebulaTitleAnimation animation;
  final VoidCallback? onCompleted;

  const NebulaTitle({
    super.key,
    this.animation = NebulaTitleAnimation.scramble,
    this.onCompleted,
  });

  @override
  State<NebulaTitle> createState() => _NebulaTitleState();
}

class _NebulaTitleState extends State<NebulaTitle>
    with SingleTickerProviderStateMixin {
  static const String _text = 'NEBULA';
  static const String _chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ!@#%&*';
  static const Color _color = Color(0xFFE9E9E9);
  static const Color _highlight = Color(0xFFB8C2FF);
  static const Color _cursorColor = Color(0xFF99A6FF);
  static const int _scrambleSteps = 20;

  final Random _random = Random();

  late final AnimationController _controller;

  String _scrambleText = _text;
  int _lastStep = -1;

  Duration get _duration {
    switch (widget.animation) {
      case NebulaTitleAnimation.scramble:
        return const Duration(milliseconds: 1400);
      case NebulaTitleAnimation.riseStagger:
        return const Duration(milliseconds: 1300);
      case NebulaTitleAnimation.typewriter:
        return const Duration(milliseconds: 1300);
      case NebulaTitleAnimation.trackingIn:
        return const Duration(milliseconds: 1500);
      case NebulaTitleAnimation.blurIn:
        return const Duration(milliseconds: 1400);
      case NebulaTitleAnimation.shimmer:
        return const Duration(milliseconds: 1700);
    }
  }

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: _duration);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onCompleted?.call();
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  TextStyle _style({double letterSpacing = 2, Color color = _color}) {
    return GoogleFonts.unbounded(
      color: color,
      fontSize: 34,
      fontWeight: FontWeight.w400,
      letterSpacing: letterSpacing,
    );
  }

  double _range(double t, double start, double end) {
    return ((t - start) / (end - start)).clamp(0.0, 1.0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;

        switch (widget.animation) {
          case NebulaTitleAnimation.scramble:
            return _buildScramble(t);
          case NebulaTitleAnimation.riseStagger:
            return _buildRiseStagger(t);
          case NebulaTitleAnimation.typewriter:
            return _buildTypewriter(t);
          case NebulaTitleAnimation.trackingIn:
            return _buildTrackingIn(t);
          case NebulaTitleAnimation.blurIn:
            return _buildBlurIn(t);
          case NebulaTitleAnimation.shimmer:
            return _buildShimmer(t);
        }
      },
    );
  }

  Widget _buildScramble(double t) {
    final step = min(_scrambleSteps, (t * _scrambleSteps).floor());

    if (step != _lastStep) {
      _lastStep = step;
      final revealed = min(
        _text.length,
        ((step / _scrambleSteps) * _text.length).floor(),
      );
      _scrambleText = List.generate(_text.length, (i) {
        if (i < revealed) return _text[i];
        return _chars[_random.nextInt(_chars.length)];
      }).join();
    }

    return Text(_scrambleText, style: _style());
  }

  Widget _buildRiseStagger(double t) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_text.length, (i) {
        final start = i * 0.1;
        final p = Curves.easeOutCubic.transform(_range(t, start, start + 0.45));

        return Opacity(
          opacity: p,
          child: Transform.translate(
            offset: Offset(0, (1 - p) * 18),
            child: Text(_text[i], style: _style()),
          ),
        );
      }),
    );
  }

  Widget _buildTypewriter(double t) {
    final count = min(_text.length, (t * (_text.length + 1)).floor());
    final cursor = t < 1 ? _cursorColor : Colors.transparent;

    return Text.rich(
      TextSpan(
        style: _style(),
        children: [
          TextSpan(text: '|', style: _style(color: Colors.transparent)),
          TextSpan(text: _text.substring(0, count)),
          TextSpan(text: '|', style: _style(color: cursor)),
          TextSpan(
            text: _text.substring(count),
            style: _style(color: Colors.transparent),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingIn(double t) {
    final p = Curves.easeOutCubic.transform(t);

    return Opacity(
      opacity: _range(t, 0, 0.5),
      child: Text(_text, style: _style(letterSpacing: 2 + (1 - p) * 14)),
    );
  }

  Widget _buildBlurIn(double t) {
    final p = Curves.easeOut.transform(t);
    final sigma = (1 - p) * 14;

    final text = Opacity(
      opacity: _range(t, 0, 0.6),
      child: Transform.scale(
        scale: 1.08 - 0.08 * p,
        child: Text(_text, style: _style()),
      ),
    );

    if (sigma < 0.1) return text;

    return ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: sigma,
        sigmaY: sigma,
        tileMode: TileMode.decal,
      ),
      child: text,
    );
  }

  Widget _buildShimmer(double t) {
    final sweep = _range(t, 0.2, 1.0);

    return Opacity(
      opacity: _range(t, 0, 0.25),
      child: ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (rect) {
          return LinearGradient(
            begin: Alignment(-2.0 + 4.0 * sweep, 0),
            end: Alignment(-1.0 + 4.0 * sweep, 0),
            colors: const [_color, _highlight, _color],
          ).createShader(rect);
        },
        child: Text(_text, style: _style(color: Colors.white)),
      ),
    );
  }
}