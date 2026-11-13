import 'package:flutter101/data/exercises_data.dart';
import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/models/exercise.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('exercícios', () {
    test('os ids são únicos', () {
      final ids = exercises.map((exercise) => exercise.id).toList();

      expect(ids.toSet().length, ids.length);
    });

    test('toda trilha tem ao menos seis exercícios', () {
      for (final trail in trails) {
        expect(exercisesForTrail(trail.id).length, greaterThanOrEqualTo(6), reason: trail.id);
      }
    });

    test('toda trilha tem os quatro tipos de exercício', () {
      for (final trail in trails) {
        final types = exercisesForTrail(trail.id).map((exercise) => exercise.type).toSet();

        expect(types, ExerciseType.values.toSet(), reason: trail.id);
      }
    });

    test('todo exercício aponta para uma trilha e uma aula que existem', () {
      for (final exercise in exercises) {
        final trail = trails.where((item) => item.id == exercise.trailId);

        expect(trail, isNotEmpty, reason: exercise.id);
        expect(
          trail.first.lessons.map((lesson) => lesson.id),
          contains(exercise.lessonId),
          reason: exercise.id,
        );
      }
    });

    test('enunciado e explicação não ficam vazios', () {
      for (final exercise in exercises) {
        expect(exercise.prompt, isNotEmpty, reason: exercise.id);
        expect(exercise.explanation, isNotEmpty, reason: exercise.id);
      }
    });

    test('a resposta certa está dentro das opções', () {
      for (final exercise in exercises) {
        if (exercise.type == ExerciseType.ordering) continue;

        expect(exercise.answer, inInclusiveRange(0, exercise.options.length - 1), reason: exercise.id);
      }
    });

    test('verdadeiro ou falso tem duas opções', () {
      for (final exercise in exercises.where((e) => e.type == ExerciseType.trueFalse)) {
        expect(exercise.options, ['Verdadeiro', 'Falso'], reason: exercise.id);
      }
    });

    test('múltipla escolha e lacuna têm ao menos três opções', () {
      final choice = exercises.where(
        (e) => e.type == ExerciseType.multipleChoice || e.type == ExerciseType.fillBlank,
      );

      for (final exercise in choice) {
        expect(exercise.options.length, greaterThanOrEqualTo(3), reason: exercise.id);
      }
    });

    test('a lacuna aparece no enunciado', () {
      for (final exercise in exercises.where((e) => e.type == ExerciseType.fillBlank)) {
        expect(exercise.prompt, contains('___'), reason: exercise.id);
      }
    });

    test('ordenação tem ao menos três etapas', () {
      for (final exercise in exercises.where((e) => e.type == ExerciseType.ordering)) {
        expect(exercise.options.length, greaterThanOrEqualTo(3), reason: exercise.id);
      }
    });

    test('as opções de um exercício não se repetem', () {
      for (final exercise in exercises) {
        expect(exercise.options.toSet().length, exercise.options.length, reason: exercise.id);
      }
    });

    test('o rótulo do tipo existe para todos os tipos', () {
      for (final exercise in exercises) {
        expect(exercise.typeLabel, isNotEmpty, reason: exercise.id);
      }
    });
  });

  group('presentationOrder', () {
    test('é uma permutação das opções', () {
      for (final exercise in exercises) {
        final order = exercise.presentationOrder();

        expect(order.length, exercise.options.length, reason: exercise.id);
        expect(order.toSet().length, order.length, reason: exercise.id);
        expect(order.every((i) => i >= 0 && i < exercise.options.length), isTrue, reason: exercise.id);
      }
    });

    test('é estável para o mesmo exercício', () {
      for (final exercise in exercises) {
        expect(exercise.presentationOrder(), exercise.presentationOrder(), reason: exercise.id);
      }
    });

    test('em ordenação nunca começa já na ordem certa', () {
      for (final exercise in exercises.where((e) => e.type == ExerciseType.ordering)) {
        final order = exercise.presentationOrder();
        final identity = List<int>.generate(order.length, (i) => i);

        expect(order, isNot(identity), reason: exercise.id);
      }
    });

    test('fora de ordenação mantém a ordem original', () {
      for (final exercise in exercises.where((e) => e.type != ExerciseType.ordering)) {
        final identity = List<int>.generate(exercise.options.length, (i) => i);

        expect(exercise.presentationOrder(), identity, reason: exercise.id);
      }
    });
  });
}
