import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/models/resume_profile.dart';
import 'package:flutter101/services/trail_start.dart';
import 'package:flutter_test/flutter_test.dart';

ResumeProfile _profile(SkillLevel level, List<ResumeSkill> skills) {
  return ResumeProfile(skills: skills, level: level);
}

ResumeSkill _flutter(int proficiency) {
  return ResumeSkill(
    name: 'Flutter',
    category: SkillCategory.frameworks,
    proficiency: proficiency,
  );
}

void main() {
  const calculator = TrailStartCalculator();
  final mobile = trails.firstWhere((trail) => trail.id == 'mobile');
  final game = trails.firstWhere((trail) => trail.id == 'game');
  final total = mobile.lessons.length;

  test('iniciante começa na primeira aula', () {
    final start = calculator.startFor(
      mobile,
      _profile(SkillLevel.beginner, [_flutter(4)]),
    );

    expect(start.lessonIndex, 0);
    expect(start.skipsLessons, isFalse);
  });

  test('intermediário pula o primeiro terço da trilha', () {
    final start = calculator.startFor(
      mobile,
      _profile(SkillLevel.intermediate, [_flutter(3)]),
    );

    expect(start.lessonIndex, total ~/ 3);
    expect(start.lessonNumber, total ~/ 3 + 1);
  });

  test('avançado pula dois terços da trilha', () {
    final start = calculator.startFor(
      mobile,
      _profile(SkillLevel.advanced, [_flutter(4)]),
    );

    expect(start.lessonIndex, total * 2 ~/ 3);
  });

  test('o nível na trilha não passa do que as habilidades mostram', () {
    final start = calculator.startFor(
      mobile,
      _profile(SkillLevel.advanced, [_flutter(3)]),
    );

    expect(start.level, SkillLevel.intermediate);
    expect(start.lessonIndex, total ~/ 3);
  });

  test('trilha sem relação com o perfil começa do início', () {
    final start = calculator.startFor(
      game,
      _profile(SkillLevel.intermediate, [_flutter(4)]),
    );

    expect(start.lessonIndex, 0);
  });

  test('habilidade só citada não permite pular aulas', () {
    final start = calculator.startFor(
      mobile,
      _profile(SkillLevel.intermediate, [_flutter(1)]),
    );

    expect(start.lessonIndex, 0);
  });

  test('o nível escolhido na tela vale quando é menor que o do perfil', () {
    final start = calculator.startFor(
      mobile,
      _profile(SkillLevel.advanced, [_flutter(4)]),
      level: SkillLevel.beginner,
    );

    expect(start.lessonIndex, 0);
  });

  test('perfil genérico começa do início', () {
    final start = calculator.startFor(mobile, const ResumeProfile.generic());

    expect(start.lessonIndex, 0);
  });
}