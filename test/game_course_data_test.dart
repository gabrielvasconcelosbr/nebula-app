import 'package:flutter101/data/exercises_data.dart';
import 'package:flutter101/data/game_course_data.dart';
import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/services/trail_recommender.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final game = trails.firstWhere((trail) => trail.id == 'game');

  group('curso de Unity', () {
    test('tem 71 aulas com ids sequenciais', () {
      expect(gameLessons.length, 71);

      for (int i = 0; i < gameLessons.length; i++) {
        expect(gameLessons[i].id, 'game-${i + 1}');
      }
    });

    test('todo vídeo tem um id válido do YouTube e nenhum se repete', () {
      final ids = gameLessons.map((lesson) => lesson.videoId).toList();
      final pattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

      expect(ids.every((id) => id != null && pattern.hasMatch(id)), isTrue);
      expect(ids.toSet().length, ids.length);
    });

    test('toda aula tem título e duração positiva', () {
      for (final lesson in gameLessons) {
        expect(lesson.title.trim(), isNotEmpty, reason: lesson.id);
        expect(lesson.seconds, isNotNull, reason: lesson.id);
        expect(lesson.seconds!, greaterThan(0), reason: lesson.id);
      }
    });

    test('nenhum título carrega a numeração ou o nome do curso', () {
      for (final lesson in gameLessons) {
        expect(RegExp(r'\[[^\]]*#\]').hasMatch(lesson.title), isFalse, reason: lesson.id);
        expect(lesson.title.contains('Curso Unity 6'), isFalse, reason: lesson.id);
        expect(lesson.title.contains('Curso de Unity 6'), isFalse, reason: lesson.id);
        expect(lesson.title.contains(' | '), isFalse, reason: lesson.id);
      }
    });

    test('a primeira e a última aula são as da playlist', () {
      expect(gameLessons.first.videoId, 'p9UAmas6iuA');
      expect(gameLessons.first.title, 'Introdução ao Módulo 1');
      expect(gameLessons.last.videoId, 'SjNqotwdAOY');
      expect(gameLessons.last.title, 'Efeitos Sonoros no Unity');
    });

    test('o segundo módulo começa na aula 34', () {
      expect(gameLessons[33].title, 'Introdução ao Módulo 2');
      expect(gameLessons[33].videoId, 'XLfl6H_fmfg');
    });

    test('a duração da trilha bate com a soma das aulas', () {
      final total = gameLessons.fold<int>(0, (sum, lesson) => sum + (lesson.seconds ?? 0));

      expect(game.duration, gameTotalDuration);
      expect(durationMinutes(gameTotalDuration), (total / 60).round());
    });

    test('a trilha usa a lista do curso e guarda o crédito', () {
      expect(identical(game.lessons, gameLessons), isTrue);
      expect(game.instructor, gameChannelName);
      expect(game.playlistUrl, gamePlaylistUrl);
      expect(gamePlaylistUrl, contains('list=PLARDsRa4d7UyZF3cf9tbp_6vN3M737DY2'));
    });

    test('as tags falam de Unity e C#, não mais de C++', () {
      expect(game.tags, containsAll(['Unity', 'C#']));
      expect(game.tags.contains('C++'), isFalse);
    });

    test('os exercícios de Game Dev apontam para aulas que existem', () {
      final ids = gameLessons.map((lesson) => lesson.id).toSet();
      final gameExercises = exercises.where((item) => item.trailId == 'game');

      expect(gameExercises, isNotEmpty);

      for (final exercise in gameExercises) {
        expect(ids.contains(exercise.lessonId), isTrue, reason: exercise.id);
      }
    });
  });
}
