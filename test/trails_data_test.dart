import 'package:flutter101/data/game_course_data.dart';
import 'package:flutter101/data/mobile_course_data.dart';
import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/data/ux_course_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('trilhas', () {
    test('existem as quatro trilhas do protótipo', () {
      expect(trails.map((trail) => trail.id).toList(), ['ux', 'mobile', 'game', 'api']);
    });

    test('cada trilha tem suas aulas com ids únicos', () {
      for (final trail in trails) {
        final expected = switch (trail.id) {
          'ux' => uxLessons.length,
          'game' => gameLessons.length,
          'mobile' => mobileLessons.length,
          _ => 10,
        };

        expect(trail.lessons.length, expected, reason: trail.title);

        final ids = trail.lessons.map((lesson) => lesson.id).toSet();
        expect(ids.length, trail.lessons.length, reason: trail.title);
        expect(ids.every((id) => id.startsWith('${trail.id}-')), isTrue);
      }
    });

    test('os ids das aulas não se repetem entre trilhas', () {
      final all = [
        for (final trail in trails) ...trail.lessons.map((lesson) => lesson.id),
      ];

      expect(all.toSet().length, all.length);
    });

    test('os textos obrigatórios não estão vazios', () {
      for (final trail in trails) {
        expect(trail.title.trim(), isNotEmpty);
        expect(trail.subtitle.trim(), isNotEmpty);
        expect(trail.description.trim(), isNotEmpty);
        expect(trail.instructor.trim(), isNotEmpty);
        expect(trail.lessons.every((lesson) => lesson.title.trim().isNotEmpty), isTrue);
      }
    });

    test('as frações do ícone de cada trilha estão entre 0 e 1', () {
      for (final trail in trails) {
        expect(trail.iconFractionW, inInclusiveRange(0.1, 1.0), reason: trail.title);
        expect(trail.iconFractionH, inInclusiveRange(0.1, 1.0), reason: trail.title);
      }
    });

    test('a lista mostra "API Rest" e o detalhe "API REST"', () {
      final api = trails.firstWhere((trail) => trail.id == 'api');

      expect(api.listTitle, 'API Rest');
      expect(api.title, 'API REST');
    });
  });
}
