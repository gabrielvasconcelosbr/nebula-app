import '../data/trails_data.dart';
import '../models/trail.dart';

class LessonHit {
  final Trail trail;
  final Lesson lesson;

  const LessonHit(this.trail, this.lesson);
}

class CatalogSearch {
  static const int minLength = 2;

  static const String _from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  static const String _to = 'aaaaaeeeeiiiiooooouuuucn';

  static String normalize(String input) {
    final buffer = StringBuffer();

    for (final rune in input.toLowerCase().runes) {
      final char = String.fromCharCode(rune);
      final index = _from.indexOf(char);
      buffer.write(index >= 0 ? _to[index] : char);
    }

    return buffer.toString();
  }

  static List<String> tokens(String query) {
    return normalize(query)
        .split(RegExp(r'[^a-z0-9+#]+'))
        .where((token) => token.isNotEmpty)
        .toList();
  }

  static bool isSearchable(String query) {
    return normalize(query).trim().length >= minLength && tokens(query).isNotEmpty;
  }

  static bool _matches(String text, List<String> queryTokens) {
    final haystack = normalize(text);
    return queryTokens.every(haystack.contains);
  }

  static List<Trail> searchTrails(String query, {List<Trail>? catalog}) {
    if (!isSearchable(query)) return [];

    final queryTokens = tokens(query);

    return (catalog ?? trails).where((trail) {
      final text = '${trail.title} ${trail.listTitle} ${trail.subtitle} '
          '${trail.tags.join(' ')} ${trail.description}';
      return _matches(text, queryTokens);
    }).toList();
  }

  static List<LessonHit> searchLessons(String query, {List<Trail>? catalog}) {
    if (!isSearchable(query)) return [];

    final queryTokens = tokens(query);

    return [
      for (final trail in catalog ?? trails)
        for (final lesson in trail.lessons)
          if (_matches(lesson.title, queryTokens)) LessonHit(trail, lesson),
    ];
  }
}