import 'dart:convert';

import '../models/resume_profile.dart';
import 'experience_level.dart';

/// Converte a resposta do Gemini num ResumeProfile e garante as regras
/// do app, mesmo que a IA não as cumpra à risca.
class ResumeAiParser {
  const ResumeAiParser();

  static const int maxSkills = 30;

  ResumeProfile parse(String? responseText, {DateTime? today}) {
    if (responseText == null || responseText.trim().isEmpty) {
      throw const FormatException('A IA devolveu uma resposta vazia.');
    }

    final decoded = jsonDecode(responseText);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('A resposta da IA está fora do formato.');
    }

    try {
      const calculator = ExperienceLevel();
      final experiences = decoded['experiences'];
      final months = calculator.totalMonths(
        experiences is List ? experiences : null,
        today: today,
      );

      final profile = ResumeProfile.fromJson(decoded)
          .copyWith(level: calculator.levelFor(months));

      return sanitize(profile);
    } on TypeError {
      throw const FormatException('A resposta da IA está fora do formato.');
    }
  }

  ResumeProfile sanitize(ResumeProfile profile) {
    // 1. Remove habilidades sem nome e repetidas ("Java" e "java")
    final seen = <String>{};
    final skills = <ResumeSkill>[
      for (final skill in profile.skills)
        if (skill.name.trim().isNotEmpty && seen.add(skill.key)) skill,
    ].take(maxSkills).toList();

    // 2. No máximo 5 destaques: ficam os de maior proficiência
    final highlighted = skills.where((skill) => skill.highlighted).toList()
      ..sort((a, b) => b.proficiency.compareTo(a.proficiency));
    final keep = highlighted
        .take(ResumeProfile.maxHighlights)
        .map((skill) => skill.key)
        .toSet();

    final limited = [
      for (final skill in skills)
        skill.highlighted && !keep.contains(skill.key)
            ? skill.copyWith(highlighted: false)
            : skill,
    ];

    // 3. No máximo 3 áreas de foco e, por fim, o mínimo de destaques
    return profile
        .copyWith(skills: limited, focusAreas: profile.focusAreas.take(3).toList())
        .withDefaultHighlights();
  }
}