import '../models/resume_profile.dart';
import '../models/trail.dart';
import 'catalog_search.dart';

const Map<String, List<String>> _trailKeywords = {
  'ux': ['ux', 'ui', 'figma', 'design', 'usuario', 'usabil*', 'prototip*', 'wireframe*', 'jornada'],
  'mobile': ['flutter', 'dart', 'android', 'ios', 'kotlin', 'swift', 'mobile', 'xcode'],
  'game': ['unity', 'unreal', 'godot', 'game', 'jogo', 'jogos', 'c#', 'c++', 'opengl'],
  'api': [
    'api',
    'rest',
    'java',
    'spring',
    'sql',
    'node',
    'backend',
    'http',
    'json',
    'postman',
    'microsserv*',
    'junit',
    'python',
    'django',
    'flask',
  ],
};

const Map<String, String> _focusPhrases = {
  'ux': 'princípios de UX e pesquisa com usuários',
  'mobile': 'desenvolvimento de apps mobile',
  'game': 'criação de jogos',
  'api': 'integração e criação de APIs REST',
};

class TrailMatch {
  final Trail trail;
  final int score;
  final List<String> matchedSkills;

  const TrailMatch({
    required this.trail,
    required this.score,
    required this.matchedSkills,
  });
}

bool _matches(String keyword, String normalizedName, List<String> tokens) {
  if (keyword.contains(' ')) return normalizedName.contains(keyword);

  if (keyword.endsWith('*')) {
    final prefix = keyword.substring(0, keyword.length - 1);
    return tokens.any((token) => token.startsWith(prefix));
  }

  return tokens.contains(keyword);
}

List<TrailMatch> recommendTrails(ResumeProfile profile, Iterable<Trail> catalog) {
  final trails = catalog.toList();
  final matches = <TrailMatch>[];

  for (final trail in trails) {
    final keywords = _trailKeywords[trail.id] ?? const <String>[];
    var score = 0;
    final matched = <String>[];

    for (final skill in profile.skills) {
      final normalized = CatalogSearch.normalize(skill.name);
      final tokens = CatalogSearch.tokens(skill.name);

      if (keywords.any((keyword) => _matches(keyword, normalized, tokens))) {
        score += skill.highlighted ? 2 : 1;
        matched.add(skill.name);
      }
    }

    matches.add(TrailMatch(trail: trail, score: score, matchedSkills: matched));
  }

  final order = {for (int i = 0; i < trails.length; i++) trails[i].id: i};

  matches.sort((a, b) {
    final byScore = b.score.compareTo(a.score);

    if (byScore != 0) return byScore;

    return order[a.trail.id]!.compareTo(order[b.trail.id]!);
  });

  return matches;
}

List<String> focusAreasFor(ResumeProfile profile, List<TrailMatch> matches) {
  if (profile.focusAreas.isNotEmpty) return profile.focusAreas.take(3).toList();

  return [
    for (final match in matches.take(3))
      if (_focusPhrases.containsKey(match.trail.id)) _focusPhrases[match.trail.id]!,
  ];
}

List<String> focusLines(List<String> areas) {
  if (areas.isEmpty) return const [];

  final lines = <String>[];

  for (int i = 0; i < areas.length; i++) {
    final isLast = i == areas.length - 1;
    final isBeforeLast = i == areas.length - 2;

    if (isLast) {
      lines.add('${areas[i]}.');
    } else if (isBeforeLast) {
      lines.add('${areas[i]} e');
    } else {
      lines.add('${areas[i]},');
    }
  }

  return lines;
}

int? durationMinutes(String duration) {
  final hours = RegExp(r'(\d+)\s*h').firstMatch(duration);
  final minutes = RegExp(r'(\d+)\s*min').firstMatch(duration);

  if (hours == null && minutes == null) return null;

  final h = hours == null ? 0 : int.parse(hours.group(1)!);
  final m = minutes == null ? 0 : int.parse(minutes.group(1)!);

  return h * 60 + m;
}
