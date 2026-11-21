import 'package:flutter101/data/exercises_data.dart';
import 'package:flutter101/data/mobile_course_data.dart';
import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/services/trail_recommender.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final mobile = trails.firstWhere((trail) => trail.id == 'mobile');

  group('curso de Mobile', () {
    test('tem 25 aulas com ids sequenciais', () {
      expect(mobileLessons.length, 25);

      for (int i = 0; i < mobileLessons.length; i++) {
        expect(mobileLessons[i].id, 'mobile-${i + 1}');
      }
    });

    test('todo vídeo tem um id válido do YouTube e nenhum se repete', () {
      final ids = mobileLessons.map((lesson) => lesson.videoId).toList();
      final pattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

      expect(ids.every((id) => id != null && pattern.hasMatch(id)), isTrue);
      expect(ids.toSet().length, ids.length);
    });

    test('toda aula tem título e duração positiva', () {
      for (final lesson in mobileLessons) {
        expect(lesson.title.trim(), isNotEmpty, reason: lesson.id);
        expect(lesson.seconds, isNotNull, reason: lesson.id);
        expect(lesson.seconds!, greaterThan(0), reason: lesson.id);
      }
    });

    test('nenhum título carrega emoji, série ou hashtag', () {
      final emoji = RegExp('[\\u{1F300}-\\u{1FAFF}\\u{2600}-\\u{27BF}]', unicode: true);

      for (final lesson in mobileLessons) {
        expect(emoji.hasMatch(lesson.title), isFalse, reason: lesson.id);
        expect(lesson.title.contains(' | '), isFalse, reason: lesson.id);
        expect(lesson.title.contains('ZaF'), isFalse, reason: lesson.id);
        expect(lesson.title.contains('#'), isFalse, reason: lesson.id);
      }
    });

    test('a primeira e a última aula são as da playlist', () {
      expect(mobileLessons.first.videoId, 't45eGo3hHsg');
      expect(mobileLessons.last.videoId, 'emVUwCdfo4s');
      expect(mobileLessons.last.title, 'Módulo Firebase Storage');
    });

    test('os dois módulos finais são longos e ficam por último', () {
      expect(mobileLessons[23].title, 'Módulo Cloud Firestore com Flutter');
      expect(mobileLessons[23].seconds!, greaterThan(3 * 3600));
      expect(mobileLessons[24].seconds!, greaterThan(2 * 3600));
    });

    test('a duração da trilha bate com a soma das aulas', () {
      final total = mobileLessons.fold<int>(0, (sum, lesson) => sum + (lesson.seconds ?? 0));

      expect(mobile.duration, mobileTotalDuration);
      expect(durationMinutes(mobileTotalDuration), (total / 60).round());
    });

    test('a trilha usa a lista do curso e guarda o crédito', () {
      expect(identical(mobile.lessons, mobileLessons), isTrue);
      expect(mobile.instructor.trim(), isNotEmpty);
      expect(mobile.playlistUrl, mobilePlaylistUrl);
      expect(mobilePlaylistUrl, contains('list=PLgQHOfYMaGIX0qH2G_BDkO5HWeDJoZIfu'));
    });

    test('as etiquetas falam de Flutter e Firebase', () {
      expect(mobile.tags, containsAll(['Flutter', 'Firebase']));
    });

    test('os exercícios de Mobile apontam para aulas que existem', () {
      final ids = mobileLessons.map((lesson) => lesson.id).toSet();
      final mobileExercises = exercises.where((item) => item.trailId == 'mobile');

      expect(mobileExercises, isNotEmpty);

      for (final exercise in mobileExercises) {
        expect(ids.contains(exercise.lessonId), isTrue, reason: exercise.id);
      }
    });
  });
}
