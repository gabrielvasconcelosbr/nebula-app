import 'dart:math';
import '../services/catalog_search.dart';

enum SkillCategory {
  languages,
  technical,
  functional,
  programming,
  frameworks,
  enterpriseSoftware,
  tools,
  methods,
  domains,
}

extension SkillCategoryLabel on SkillCategory {
  String get label {
    switch (this) {
      case SkillCategory.languages:
        return 'Idiomas';
      case SkillCategory.technical:
        return 'Técnico';
      case SkillCategory.functional:
        return 'Funcional';
      case SkillCategory.programming:
        return 'Linguagens de programação';
      case SkillCategory.frameworks:
        return 'Frameworks';
      case SkillCategory.enterpriseSoftware:
        return 'Software empresarial';
      case SkillCategory.tools:
        return 'Ferramentas';
      case SkillCategory.methods:
        return 'Métodos';
      case SkillCategory.domains:
        return 'Domínios';
    }
  }
}

enum SkillLevel { beginner, intermediate, advanced }

extension SkillLevelInfo on SkillLevel {
  String get label {
    switch (this) {
      case SkillLevel.beginner:
        return 'Iniciante';
      case SkillLevel.intermediate:
        return 'Intermediário';
      case SkillLevel.advanced:
        return 'Avançado';
    }
  }

  String get description {
    switch (this) {
      case SkillLevel.beginner:
        return 'Estou começando na área';
      case SkillLevel.intermediate:
        return 'Já tenho experiência prática';
      case SkillLevel.advanced:
        return 'Domino a área e quero me aprofundar';
    }
  }
}

const List<String> proficiencyLabels = ['Noções', 'Básico', 'Médio', 'Avançado'];

String proficiencyLabel(int level) {
  return proficiencyLabels[level.clamp(1, proficiencyLabels.length).toInt() - 1];
}

class ResumeSkill {
  static const int maxProficiency = 4;

  final String name;
  final SkillCategory category;
  final int proficiency;
  final bool highlighted;

  const ResumeSkill({
    required this.name,
    required this.category,
    this.proficiency = 2,
    this.highlighted = false,
  });

  String get key => CatalogSearch.normalize(name.trim());

  ResumeSkill copyWith({int? proficiency, bool? highlighted}) {
    return ResumeSkill(
      name: name,
      category: category,
      proficiency: proficiency ?? this.proficiency,
      highlighted: highlighted ?? this.highlighted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category.name,
      'proficiency': proficiency,
      'highlighted': highlighted,
    };
  }

  factory ResumeSkill.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String?;
    final proficiency = (json['proficiency'] as num?)?.toInt() ?? 2;

    return ResumeSkill(
      name: json['name'] as String,
      category: SkillCategory.values.firstWhere(
        (category) => category.name == categoryName,
        orElse: () => SkillCategory.technical,
      ),
      proficiency: proficiency.clamp(1, maxProficiency).toInt(),
      highlighted: json['highlighted'] as bool? ?? false,
    );
  }
}

/// Liga uma aula do catálogo às habilidades que ela trabalha.
/// A IA cria as ligações; o app decide, depois da revisão, se a pessoa
/// já domina a aula ou se ela é uma boa sugestão de estudo.
class LessonLink {
  final String lesson;
  final List<String> skills;

  const LessonLink({required this.lesson, this.skills = const []});

  Map<String, dynamic> toJson() => {'lesson': lesson, 'skills': skills};

  factory LessonLink.fromJson(Map<String, dynamic> json) {
    return LessonLink(
      lesson: json['lesson'] as String? ?? '',
      skills: (json['skills'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
    );
  }
}

class ResumeProfile {
  static const int minHighlights = 3;
  static const int maxHighlights = 5;

  final List<ResumeSkill> skills;
  final SkillLevel level;
  final List<String> focusAreas;
  final bool isGeneric;
  final List<LessonLink> lessonLinks;

  const ResumeProfile({
    required this.skills,
    this.level = SkillLevel.beginner,
    this.focusAreas = const [],
    this.isGeneric = false,
    this.lessonLinks = const [],
  });

  const ResumeProfile.generic()
      : skills = const [],
        level = SkillLevel.beginner,
        focusAreas = const [],
        isGeneric = true,
        lessonLinks = const [];

  List<ResumeSkill> get highlighted => skills.where((skill) => skill.highlighted).toList();

  int get highlightedCount => highlighted.length;

  bool get canHighlightMore => highlightedCount < maxHighlights;

  int get requiredHighlights => min(minHighlights, skills.length);

  bool get canContinue {
    return skills.isNotEmpty &&
        highlightedCount >= requiredHighlights &&
        highlightedCount <= maxHighlights;
  }

  Map<SkillCategory, List<ResumeSkill>> get byCategory {
    final grouped = <SkillCategory, List<ResumeSkill>>{};

    for (final category in SkillCategory.values) {
      final items = skills.where((skill) => skill.category == category).toList();

      if (items.isNotEmpty) grouped[category] = items;
    }

    return grouped;
  }

  bool hasSkill(String name) {
    final key = CatalogSearch.normalize(name.trim());

    return skills.any((skill) => skill.key == key);
  }

  ResumeProfile copyWith({
    List<ResumeSkill>? skills,
    SkillLevel? level,
    List<String>? focusAreas,
    bool? isGeneric,
    List<LessonLink>? lessonLinks,
  }) {
    return ResumeProfile(
      skills: skills ?? this.skills,
      level: level ?? this.level,
      focusAreas: focusAreas ?? this.focusAreas,
      isGeneric: isGeneric ?? this.isGeneric,
      lessonLinks: lessonLinks ?? this.lessonLinks,
    );
  }

  ResumeProfile toggleHighlight(ResumeSkill target) {
    final turningOn = !target.highlighted;

    if (turningOn && !canHighlightMore) return this;

    return copyWith(
      skills: [
        for (final skill in skills)
          skill.key == target.key ? skill.copyWith(highlighted: turningOn) : skill,
      ],
    );
  }

  ResumeProfile setProficiency(ResumeSkill target, int level) {
    final clamped = level.clamp(1, ResumeSkill.maxProficiency).toInt();
    final matches = skills.where((skill) => skill.key == target.key);

    if (matches.isEmpty || matches.first.proficiency == clamped) return this;

    return copyWith(
      skills: [
        for (final skill in skills)
          skill.key == target.key ? skill.copyWith(proficiency: clamped) : skill,
      ],
    );
  }

  ResumeProfile removeSkill(ResumeSkill target) {
    return copyWith(
      skills: [
        for (final skill in skills)
          if (skill.key != target.key) skill,
      ],
    );
  }

  ResumeProfile addSkill(String name, SkillCategory category, {int proficiency = 2}) {
    final clean = name.trim().replaceAll(RegExp(r'\s+'), ' ');

    if (clean.isEmpty || hasSkill(clean)) return this;

    return copyWith(
      skills: [
        ...skills,
        ResumeSkill(name: clean, category: category, proficiency: proficiency),
      ],
    );
  }

  ResumeProfile withDefaultHighlights() {
    if (highlightedCount >= requiredHighlights) return this;

    final candidates = skills.where((skill) => !skill.highlighted).toList()
      ..sort((a, b) => b.proficiency.compareTo(a.proficiency));
    final missing = requiredHighlights - highlightedCount;
    final chosen = candidates.take(missing).map((skill) => skill.key).toSet();

    return copyWith(
      skills: [
        for (final skill in skills)
          chosen.contains(skill.key) ? skill.copyWith(highlighted: true) : skill,
      ],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'skills': skills.map((skill) => skill.toJson()).toList(),
      'level': level.name,
      'focusAreas': focusAreas,
      'isGeneric': isGeneric,
      'lessonLinks': lessonLinks.map((link) => link.toJson()).toList(),
    };
  }

  factory ResumeProfile.fromJson(Map<String, dynamic> json) {
    final levelName = json['level'] as String?;

    return ResumeProfile(
      skills: (json['skills'] as List<dynamic>)
          .map((item) => ResumeSkill.fromJson(item as Map<String, dynamic>))
          .toList(),
      level: SkillLevel.values.firstWhere(
        (level) => level.name == levelName,
        orElse: () => SkillLevel.beginner,
      ),
      focusAreas: (json['focusAreas'] as List<dynamic>? ?? const []).cast<String>(),
      isGeneric: json['isGeneric'] as bool? ?? false,
      lessonLinks: (json['lessonLinks'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(LessonLink.fromJson)
          .where((link) => link.lesson.isNotEmpty)
          .toList(),
    );
  }
}
