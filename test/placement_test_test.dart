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

  group('correção por tipo', () {
    const single = PlacementQuestion(
      trailId: 'x',
      block: 1,
      prompt: 'Escolha única',
      options: ['A', 'B', 'C', 'D'],
      correctIndex: 2,
    );
    const multiple = PlacementQuestion.multiple(
      trailId: 'x',
      block: 1,
      prompt: 'Múltipla escolha',
      options: ['A', 'B', 'C', 'D'],
      correctIndexes: [0, 3],
    );
    const openText = PlacementQuestion.open(
      trailId: 'x',
      block: 1,
      prompt: 'O que significa a sigla CSD?',
      acceptedAnswers: ['Certezas, Suposições e Dúvidas'],
    );
    const openCode = PlacementQuestion.open(
      trailId: 'x',
      block: 1,
      prompt: 'Complete o comando',
      acceptedAnswers: ['flutter create'],
      isCode: true,
    );

    test('escolha única', () {
      expect(test_.isCorrect(single, 2), isTrue);
      expect(test_.isCorrect(single, 1), isFalse);
      expect(test_.isCorrect(single, null), isFalse);
    });

    test('múltipla escolha exige exatamente as opções certas', () {
      expect(test_.isCorrect(multiple, {0, 3}), isTrue);
      expect(test_.isCorrect(multiple, {3, 0}), isTrue);
      expect(test_.isCorrect(multiple, {0}), isFalse);
      expect(test_.isCorrect(multiple, {0, 1, 3}), isFalse);
      expect(test_.isCorrect(multiple, <int>{}), isFalse);
    });

    test('resposta aberta ignora maiúsculas, acentos, espaços e ponto final', () {
      expect(test_.isCorrect(openText, '  certezas, suposicoes   e duvidas. '), isTrue);
      expect(test_.isCorrect(openText, 'Certezas e Dúvidas'), isFalse);
      expect(test_.isCorrect(openText, ''), isFalse);
    });

    test('resposta de código ignora todos os espaços e o ponto e vírgula', () {
      expect(test_.isCorrect(openCode, 'Flutter  Create;'), isTrue);
      expect(test_.isCorrect(openCode, 'flutter new'), isFalse);
    });
  });

  test('com 6 perguntas por terço, passa quem erra no máximo uma', () {
    final questions = [
      for (var block = 1; block <= 2; block++)
        for (var i = 0; i < 6; i++)
          PlacementQuestion(
            trailId: 'x',
            block: block,
            prompt: 'Pergunta $block.$i',
            options: const ['A', 'B', 'C', 'D'],
            correctIndex: 0,
          ),
    ];

    Map<PlacementQuestion, Object?> rightIn(int block1, int block2) {
      var r1 = 0;
      var r2 = 0;
      return {
        for (final q in questions)
          q: (q.block == 1 ? r1++ < block1 : r2++ < block2) ? 0 : 1,
      };
    }

    expect(test_.levelFrom(questions, rightIn(6, 6)), SkillLevel.advanced);
    expect(test_.levelFrom(questions, rightIn(5, 5)), SkillLevel.advanced);
    expect(test_.levelFrom(questions, rightIn(5, 4)), SkillLevel.intermediate);
    expect(test_.levelFrom(questions, rightIn(4, 6)), SkillLevel.beginner);
  });
}