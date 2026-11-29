import 'package:flutter101/data/placement_questions_data.dart';
import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/models/placement_question.dart';
import 'package:flutter101/models/resume_profile.dart';
import 'package:flutter101/services/placement_test.dart';
import 'package:flutter101/services/trail_start.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const test_ = PlacementTest();
  final mobile = trails.firstWhere((trail) => trail.id == 'mobile');
  final questions = test_.questionsFor(mobile);

  /// Responde certo as perguntas indicadas e erra as outras.
  Map<PlacementQuestion, int?> answer({
    required int rightInBlock1,
    required int rightInBlock2,
  }) {
    final answers = <PlacementQuestion, int?>{};
    var right1 = 0;
    var right2 = 0;

    for (final question in questions) {
      final wrong = (question.correctIndex + 1) % question.options.length;
      if (question.block == 1) {
        answers[question] = right1++ < rightInBlock1 ? question.correctIndex : wrong;
      } else {
        answers[question] = right2++ < rightInBlock2 ? question.correctIndex : wrong;
      }
    }

    return answers;
  }

  group('banco de perguntas', () {
    test('toda trilha tem 3 perguntas em cada terço', () {
      for (final trail in trails) {
        final mine = test_.questionsFor(trail);
        expect(mine.where((q) => q.block == 1).length, 3, reason: trail.id);
        expect(mine.where((q) => q.block == 2).length, 3, reason: trail.id);
      }
    });

    test('toda pergunta tem 4 opções diferentes e uma resposta válida', () {
      for (final question in placementQuestions) {
        expect(question.options.length, 4, reason: question.prompt);
        expect(question.options.toSet().length, 4, reason: question.prompt);
        expect(question.correctIndex, inInclusiveRange(0, 3), reason: question.prompt);
      }
    });

    test('as perguntas começam pelo 1º terço', () {
      expect(questions.first.block, 1);
      expect(questions.last.block, 2);
    });
  });

  group('resultado', () {
    test('acertar tudo dá Avançado', () {
      final level = test_.levelFrom(
        questions,
        answer(rightInBlock1: 3, rightInBlock2: 3),
      );

      expect(level, SkillLevel.advanced);
    });

    test('passar só no 1º terço dá Intermediário', () {
      final level = test_.levelFrom(
        questions,
        answer(rightInBlock1: 3, rightInBlock2: 1),
      );

      expect(level, SkillLevel.intermediate);
    });

    test('2 de 3 já passa no terço', () {
      final level = test_.levelFrom(
        questions,
        answer(rightInBlock1: 2, rightInBlock2: 0),
      );

      expect(level, SkillLevel.intermediate);
    });

    test('acertar o 2º terço sem passar no 1º não pula nada', () {
      final level = test_.levelFrom(
        questions,
        answer(rightInBlock1: 1, rightInBlock2: 3),
      );

      expect(level, SkillLevel.beginner);
    });

    test('"Não sei" conta como erro', () {
      final answers = {for (final question in questions) question: null};

      expect(test_.levelFrom(questions, answers), SkillLevel.beginner);
    });
  });

  test('o resultado vira a aula inicial pela mesma regra dos terços', () {
    const calculator = TrailStartCalculator();
    final start = calculator.startAtLevel(mobile, SkillLevel.advanced);

    expect(start.lessonIndex, mobile.lessons.length * 2 ~/ 3);
  });
}