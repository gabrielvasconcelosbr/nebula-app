import 'dart:convert';

import 'package:flutter101/models/resume_profile.dart';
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

String _response(
  List<Map<String, dynamic>> skills, {
  List<Map<String, dynamic>> experiences = const [],
}) {
  return jsonEncode({'skills': skills, 'experiences': experiences});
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

  test('limita a 30 habilidades', () {
    final profile = parser.parse(_response([
      for (var i = 1; i <= 35; i++) _skill('Skill $i', 2),
    ]));

    expect(profile.skills.length, ResumeAiParser.maxSkills);
  });

  test('calcula o nível pelas experiências', () {
    final profile = parser.parse(
      _response(
        [_skill('ServiceNow', 3)],
        experiences: [
          {'type': 'internship', 'start': '2025-08', 'end': ''},
        ],
      ),
      today: DateTime(2026, 11, 28),
    );

    expect(profile.level, SkillLevel.intermediate);
  });

  test('rejeita respostas inválidas', () {
    expect(() => parser.parse(null), throwsFormatException);
    expect(() => parser.parse('isso não é JSON'), throwsFormatException);
    expect(() => parser.parse('{"level": "beginner"}'), throwsFormatException);
  });
}