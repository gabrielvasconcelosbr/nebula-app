import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/start_flow.dart';
import '../styles.dart';
import '../widgets/nebula_title.dart';
import '../widgets/splash_glow.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const NebulaTitleAnimation _titleAnimation =
      NebulaTitleAnimation.riseStagger;
  static const Duration _glowDuration = Duration(milliseconds: 1500);
  static const Duration _holdAfterGlow = Duration(milliseconds: 800);

  late final AnimationController _glowController;
  late final Animation<double> _glowOpacity;

  Timer? _navigateTimer;

  @override
  void initState() {
    super.initState();

    _glowController = AnimationController(
      vsync: this,
      duration: _glowDuration,
    );
    _glowOpacity = CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeOut,
    );

    _glowController.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;

      _navigateTimer = Timer(_holdAfterGlow, () {
        if (!mounted) return;
        StartFlow.go(context);
      });
    });
  }

  void _onTitleCompleted() {
    if (!mounted) return;
    _glowController.forward();
  }

  @override
  void dispose() {
    _navigateTimer?.cancel();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FadeTransition(
              opacity: _glowOpacity,
              child: const SplashGlow(),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                NebulaTitle(
                  animation: _titleAnimation,
                  onCompleted: _onTitleCompleted,
                ),
                const SizedBox(height: 4),
                Text(
                  'Estude no ritmo do seu tempo',
                  style: GoogleFonts.unbounded(
                    color: const Color(0xFFE9E9E9),
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}