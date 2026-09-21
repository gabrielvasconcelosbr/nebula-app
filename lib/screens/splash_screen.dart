import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../styles.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const String _finalText = "NEBULA";
  static const String _chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ!@#%&*";
  final Random _random = Random();

  late String _displayText;
  Timer? _scrambleTimer;
  int _revealedCount = 0;

  late AnimationController _glowController;
  late Animation<double> _glowOpacity;

  @override
  void initState() {
    super.initState();

    _displayText = _finalText;

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _glowOpacity = CurvedAnimation(parent: _glowController, curve: Curves.easeOut);

    _startScrambleEffect();

    Timer(const Duration(seconds: 10), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    });
  }

  void _startScrambleEffect() {
    int tick = 0;
    const totalTicks = 18;

    _scrambleTimer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
      tick++;

      _revealedCount = ((tick / totalTicks) * _finalText.length).floor();
      if (_revealedCount > _finalText.length) _revealedCount = _finalText.length;

      setState(() {
        _displayText = List.generate(_finalText.length, (i) {
          if (i < _revealedCount) return _finalText[i];
          return _chars[_random.nextInt(_chars.length)];
        }).join();
      });

      if (tick >= totalTicks) {
        timer.cancel();
        setState(() => _displayText = _finalText);
        _glowController.forward();
      }
    });
  }

  @override
  void dispose() {
    _scrambleTimer?.cancel();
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
            bottom: 0,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _glowOpacity,
              child: Container(
                height: MediaQuery.of(context).size.height * 0.55,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, 1.6),
                    radius: 1.1,
                    colors: [
                      const Color(0xFF6C7CE8).withValues(alpha: 0.9),
                      Styles.bgBlack.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _displayText,
                  style: GoogleFonts.unbounded(
                    color: Styles.whitePrimary,
                    fontSize: 34,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Estude no ritmo do seu tempo",
                  style: GoogleFonts.unbounded(
                    color: Styles.whitePrimary,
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