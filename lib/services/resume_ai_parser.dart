import 'dart:convert';

import '../models/resume_profile.dart';
import 'experience_level.dart';
import '../data/trails_data.dart';
import 'catalog_search.dart';

/// Converte a resposta do Gemini num ResumeProfile e garante as regras
/// do app, mesmo que a IA não as cumpra à risca.
class ResumeAiParser {
  const ResumeAiParser();

  static const int maxSkills = 30;

    /// Títulos das aulas do app, indexados pela versão "normalizada"
  /// (minúsculas, sem acento), para comparar sem se importar com a grafia.
  static final Map<String, String> _lessonTitles = {
    for (final trail in trails)
      for (final lesson in trail.lessons)
        CatalogSearch.normalize(lesson.title): lesson.title,
  };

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

    // 3. Áreas de foco válidas e, por fim, o mínimo de destaques
    return profile
        .copyWith(skills: limited, focusAreas: _validFocusAreas(profile.focusAreas))
        .withDefaultHighlights();
  }
  /// Troca cada área de foco pelo título oficial da aula e descarta as
  /// que não existem no catálogo. Se nenhuma bater, mantém as originais.
  List<String> _validFocusAreas(List<String> areas) {
    final valid = <String>[];

    for (final area in areas) {
      final cleaned = area.trim().replaceAll(RegExp(r'[.\s]+$'), '');
      final title = _lessonTitles[CatalogSearch.normalize(cleaned)];
      if (title != null && !valid.contains(title)) valid.add(title);
    }

    final result = valid.isEmpty ? areas : valid;
    return result.take(3).toList();
  }
}