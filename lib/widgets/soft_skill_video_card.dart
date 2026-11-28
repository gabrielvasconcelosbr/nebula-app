import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/soft_skill.dart';
import '../services/soft_skill_store.dart';
import '../styles.dart';

class SoftSkillVideoCard extends StatelessWidget {
  final SoftSkill skill;
  final double progress;
  final VoidCallback onTap;

  const SoftSkillVideoCard({
    super.key,
    required this.skill,
    required this.progress,
    required this.onTap,
  });

  String? get _youtubeId {
    final store = SoftSkillStore.instance;
    String? first;

    for (final module in skill.modules) {
      if (!module.hasVideo) continue;

      first ??= module.videoId;

      if (!store.isModuleDone(module.id)) return module.videoId;
    }

    return first;
  }

  Widget? _buildThumbnail() {
    final asset = skill.thumbnailAsset;

    if (asset != null) {
      return Image.asset(
        asset,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) {
          return const SizedBox.shrink();
        },
      );
    }

    final id = _youtubeId;

    if (id == null) return null;

    return Image.network(
      'https://i.ytimg.com/vi/$id/maxresdefault.jpg',
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) {
        return Image.network(
          'https://i.ytimg.com/vi/$id/mqdefault.jpg',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (context, error, stackTrace) {
            return const SizedBox.shrink();
          },
        );
      },
    );
  }

  String get _label {
    final percent = (progress * 100).round();
    final action = progress > 0 ? 'continuar' : 'começar';

    return '${skill.title}. $percent% concluído. Duração ${skill.durationLabel}. Toque para $action.';
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: _label,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 170,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF8C8C8C), Color(0xFFBDBDBD)],
                    ),
                  ),
                  child: _buildThumbnail(),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.05),
                        Colors.black.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Icon(
                    Icons.play_arrow_rounded,
                    size: 44,
                    color: Colors.white.withValues(alpha: 0.55),
                  ),
                ),
                Positioned(
                  top: 14,
                  right: 19,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      skill.durationLabel,
                      style: GoogleFonts.poppins(
                        color: Styles.bgBlack,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 17,
                  right: 18,
                  bottom: 16,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: SizedBox(
                      height: 4,
                      child: Stack(
                        children: [
                          Container(color: Colors.white.withValues(alpha: 0.95)),
                          FractionallySizedBox(
                            widthFactor: progress.clamp(0.0, 1.0).toDouble(),
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Styles.purplePrimary, Styles.purpleLight],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}