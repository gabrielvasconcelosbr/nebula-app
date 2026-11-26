import 'dart:convert';

import 'package:flutter101/services/resume_ai_parser.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _skill(String name, int proficiency, {bool highlighted = false}) {
  return {
    'name': name,
    'category': 'programming',
    'proficiency': proficiency,
    'highlighted': highlighted,
  };
}

String _response(List<Map<String, dynamic>> skills) {
  return jsonEncode({
    'skills': skills,
    'level': 'beginner',
    'focusAreas': ['área 1', 'área 2', 'área 3', 'área 4'],
  });
}

void main() {
  const parser = ResumeAiParser();

  test('mantém no máximo 5 destaques, priorizando a maior proficiência', () {
    final profile = parser.parse(_response([
      _skill('Java', 4, highlighted: true),
      _skill('Dart', 4, highlighted: true),
      _skill('SQL', 3, highlighted: true),
      _skill('Python', 3, highlighted: true),
      _skill('HTML', 2, highlighted: true),
      _skill('CSS', 1, highlighted: true),
    ]));

    expect(profile.highlightedCount, 5);
    expect(profile.highlighted.any((skill) => skill.name == 'CSS'), isFalse);
  });

  test('garante no mínimo 3 destaques', () {
    final profile = parser.parse(_response([
      _skill('Java', 4),
      _skill('Dart', 3),
      _skill('SQL', 2),
      _skill('CSS', 1),
    ]));

    expect(profile.highlightedCount, 3);
  });

  test('remove habilidades repetidas', () {
    final profile = parser.parse(_response([
      _skill('Java', 4),
      _skill('java', 2),
      _skill('Dart', 3),
    ]));

    expect(profile.skills.length, 2);
  });

  test('limita as áreas de foco a 3', () {
    final profile = parser.parse(_response([_skill('Java', 4)]));

    expect(profile.focusAreas.length, 3);
  });

  test('rejeita respostas inválidas', () {
    expect(() => parser.parse(null), throwsFormatException);
    expect(() => parser.parse('isso não é JSON'), throwsFormatException);
    expect(() => parser.parse('{"level": "beginner"}'), throwsFormatException);
  });

  test('limita a 30 habilidades', () {
    final profile = parser.parse(_response([
      for (var i = 1; i <= 35; i++) _skill('Skill $i', 2),
    ]));

    expect(profile.skills.length, ResumeAiParser.maxSkills);
  });

}