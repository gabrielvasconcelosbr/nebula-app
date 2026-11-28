import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/data/ux_course_data.dart';
import 'package:flutter101/services/trail_recommender.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ux = trails.firstWhere((trail) => trail.id == 'ux');

  group('curso de UX', () {
    test('tem 30 aulas com ids sequenciais', () {
      expect(uxLessons.length, 30);

      for (int i = 0; i < uxLessons.length; i++) {
        expect(uxLessons[i].id, 'ux-${i + 1}');
      }
    });

    test('todo vídeo tem um id válido do YouTube e nenhum se repete', () {
      final ids = uxLessons.map((lesson) => lesson.videoId).toList();
      final pattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

      expect(ids.every((id) => id != null && pattern.hasMatch(id)), isTrue);
      expect(ids.toSet().length, ids.length);
    });

    test('os vídeos exclusivos para membros ficam de fora', () {
      final ids = uxLessons.map((lesson) => lesson.videoId).toSet();

      expect(ids.contains('1_DQ9hESZR4'), isFalse);
      expect(ids.contains('kYZaFife_xs'), isFalse);
    });

    test('toda aula tem título e duração positiva', () {
      for (final lesson in uxLessons) {
        expect(lesson.title.trim(), isNotEmpty, reason: lesson.id);
        expect(lesson.seconds, isNotNull, reason: lesson.id);
        expect(lesson.seconds!, greaterThan(0), reason: lesson.id);
      }
    });

    test('nenhum título carrega o nome da série ou do canal', () {
      for (final lesson in uxLessons) {
        expect(lesson.title.contains(' | '), isFalse, reason: lesson.id);
        expect(lesson.title.toLowerCase().contains('chief of design'), isFalse, reason: lesson.id);
      }
    });

    test('a primeira e a última aula são as da playlist', () {
      expect(uxLessons.first.videoId, 'j1Ve9baTjoI');
      expect(uxLessons.last.videoId, 'fzVOa6HDWKM');
    });

    test('a duração da trilha bate com a soma das aulas', () {
      final total = uxLessons.fold<int>(0, (sum, lesson) => sum + (lesson.seconds ?? 0));

      expect(ux.duration, uxTotalDuration);
      expect(durationMinutes(uxTotalDuration), (total / 60).round());
    });

    test('a trilha usa a lista do curso e guarda o crédito', () {
      expect(identical(ux.lessons, uxLessons), isTrue);
      expect(ux.instructor.trim(), isNotEmpty);
      expect(ux.playlistUrl, uxPlaylistUrl);
      expect(uxPlaylistUrl, contains('list=PLwgL9IEA0PxXwYSLBFSEuxZigG07_iet-'));
    });

    test('as trilhas sem curso ainda não têm vídeo', () {
      for (final trail in trails.where((item) => item.id == 'api')) {
        expect(trail.lessons.any((lesson) => lesson.hasVideo), isFalse, reason: trail.title);
        expect(trail.playlistUrl, isNull, reason: trail.title);
      }
    });
  });
}
