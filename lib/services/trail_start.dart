import '../models/resume_profile.dart';
import '../models/trail.dart';
import 'trail_recommender.dart';

/// Onde a pessoa começa uma trilha.
class TrailStart {
  /// Nível usado nesta trilha (pode ser menor que o nível geral).
  final SkillLevel level;

  /// Posição da primeira aula a fazer, contando a partir de 0.
  final int lessonIndex;

  const TrailStart({required this.level, required this.lessonIndex});

  /// Número da aula para mostrar na tela ("Você começa na aula 9").
  int get lessonNumber => lessonIndex + 1;

  /// Se alguma aula vai ser pulada.
  bool get skipsLessons => lessonIndex > 0;
}

/// Decide em que aula a pessoa começa cada trilha.
class TrailStartCalculator {
  const TrailStartCalculator();

  /// [level]: o nível escolhido na tela. Se não vier, usa o do perfil.
  TrailStart startFor(Trail trail, ResumeProfile profile, {SkillLevel? level}) {
    const fromStart = TrailStart(level: SkillLevel.beginner, lessonIndex: 0);
    if (profile.isGeneric || trail.lessons.length < 3) return fromStart;

    final chosen = level ?? profile.level;
    final allowed = _levelAllowedBySkills(trail, profile);
    final effective = chosen.index <= allowed.index ? chosen : allowed;

    return TrailStart(
      level: effective,
      lessonIndex: _indexFor(effective, trail.lessons.length),
    );
  }

  /// Ponto de partida para um nível já conhecido, como o resultado
  /// do teste de nivelamento. Aqui não há teto pelas habilidades:
  /// o teste mede o conhecimento direto.
  TrailStart startAtLevel(Trail trail, SkillLevel level) {
    if (trail.lessons.length < 3) {
      return const TrailStart(level: SkillLevel.beginner, lessonIndex: 0);
    }
    return TrailStart(
      level: level,
      lessonIndex: _indexFor(level, trail.lessons.length),
      );
    }
  /// O teto do nível nesta trilha: a habilidade mais forte relacionada a ela.
  SkillLevel _levelAllowedBySkills(Trail trail, ResumeProfile profile) {
    final match = recommendTrails(profile, [trail]).first;

    var best = 0;
    for (final skill in profile.skills) {
      if (match.matchedSkills.contains(skill.name) && skill.proficiency > best) {
        best = skill.proficiency;
      }
    }

    if (best >= 4) return SkillLevel.advanced;
    if (best == 3) return SkillLevel.intermediate;
    return SkillLevel.beginner;
  }

  /// Iniciante: aula 1. Intermediário: pula 1/3. Avançado: pula 2/3.
  int _indexFor(SkillLevel level, int lessonCount) {
    return switch (level) {
      SkillLevel.beginner => 0,
      SkillLevel.intermediate => lessonCount ~/ 3,
      SkillLevel.advanced => lessonCount * 2 ~/ 3,
    };
  }
}