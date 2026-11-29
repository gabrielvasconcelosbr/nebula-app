import 'package:flutter101/models/resume_profile.dart';
import 'package:flutter101/services/experience_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = ExperienceLevel();
  final today = DateTime(2026, 11, 25);

  group('totalMonths', () {
    test('soma períodos separados', () {
      final months = calculator.totalMonths([
        {'type': 'residency', 'start': '2024-08', 'end': '2024-12'},
        {'type': 'residency', 'start': '2025-03', 'end': '2025-06'},
      ], today: today);

      expect(months, 9);
    });

    test('experiência em andamento conta até hoje', () {
      final months = calculator.totalMonths([
        {'type': 'internship', 'start': '2025-08', 'end': ''},
      ], today: today);

      expect(months, 16);
    });

    test('conta uma vez só os períodos sobrepostos', () {
      final months = calculator.totalMonths([
        {'type': 'job', 'start': '2020-01', 'end': '2020-12'},
        {'type': 'freelance', 'start': '2020-06', 'end': '2021-06'},
      ], today: today);

      expect(months, 18);
    });

    test('ignora datas inválidas', () {
      final months = calculator.totalMonths([
        {'type': 'job', 'start': 'ontem', 'end': '2025-01'},
        {'type': 'job', 'start': '2025-13', 'end': ''},
      ], today: today);

      expect(months, 0);
    });
  });

  test('levelFor usa os limites de 1 e 3 anos', () {
    expect(calculator.levelFor(11), SkillLevel.beginner);
    expect(calculator.levelFor(12), SkillLevel.intermediate);
    expect(calculator.levelFor(36), SkillLevel.intermediate);
    expect(calculator.levelFor(37), SkillLevel.advanced);
  });
}