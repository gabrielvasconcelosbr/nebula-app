import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/achievement.dart';
import '../services/achievement_service.dart';
import '../styles.dart';

class AchievementCelebration {
  static bool _showing = false;

  static Future<void> showIfAny(BuildContext context) async {
    if (_showing) return;
    _showing = true;

    try {
      final pending = await AchievementService.unseenUnlocked();
      if (pending.isEmpty || !context.mounted) return;

      await AchievementService.markSeen(pending.map((item) => item.id));

      for (final achievement in pending) {
        if (!context.mounted) break;

        HapticFeedback.lightImpact();

        await showDialog<void>(
          context: context,
          barrierColor: Colors.black.withValues(alpha: 0.7),
          builder: (context) => _AchievementDialog(achievement: achievement),
        );
      }
    } finally {
      _showing = false;
    }
  }
}

class _AchievementDialog extends StatelessWidget {
  final Achievement achievement;

  const _AchievementDialog({required this.achievement});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Styles.bgGray,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.elasticOut,
              builder: (context, value, child) {
                return Transform.scale(scale: value, child: child);
              },
              child: Container(
                width: 128,
                height: 128,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Styles.purplePrimary.withValues(alpha: 0.4),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: Transform.scale(
                    scale: achievement.imageScale,
                    child: Image.asset(
                      achievement.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.emoji_events_outlined,
                        color: Styles.purpleLight,
                        size: 56,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'CONQUISTA DESBLOQUEADA',
              style: GoogleFonts.poppins(
                color: Styles.purpleLight,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              achievement.title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              achievement.description,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Styles.graySecondary,
                fontSize: 13,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  colors: [Styles.purplePrimary, Styles.purpleSecondary],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.pop(context),
                  child: Center(
                    child: Text(
                      'Continuar',
                      style: GoogleFonts.poppins(
                        color: Styles.whitePrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}