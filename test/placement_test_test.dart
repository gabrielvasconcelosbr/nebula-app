import 'package:flutter101/data/placement_questions_data.dart';
import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/models/placement_question.dart';
import 'package:flutter101/models/resume_profile.dart';
import 'package:flutter101/services/placement_test.dart';
import 'package:flutter101/services/trail_start.dart';
import 'package:flutter_test/flutter_test.dart';

/// A resposta certa de uma pergunta, no formato do tipo dela.
Object? _right(PlacementQuestion question) {
  return switch (question.type) {
    QuestionType.single => question.correctIndex,
    QuestionType.multiple => question.correctIndexes.toSet(),
    QuestionType.open => question.acceptedAnswers.first,
  };
}

void main() {
  const test_ = PlacementTest();
  final mobile = trails.firstWhere((trail) => trail.id == 'mobile');
  final questions = test_.questionsFor(mobile);

  /// Responde certo as primeiras perguntas de cada terço e "Não sei" nas outras.
  Map<PlacementQuestion, Object?> answer({
    required int rightInBlock1,
    required int rightInBlock2,
  }) {
    var right1 = 0;
    var right2 = 0;

    return {
      for (final question in questions)
        question: (question.block == 1 ? right1++ < rightInBlock1 : right2++ < rightInBlock2)
            ? _right(question)
            : null,
    };
  }

  group('banco de perguntas', () {
    test('toda trilha tem 6 perguntas em cada terço, nos três tipos', () {
      for (final trail in trails) {
        final mine = test_.questionsFor(trail);

        for (final block in [1, 2]) {
          final inBlock = mine.where((q) => q.block == block).toList();
          final reason = '${trail.id}, terço $block';

          expect(inBlock.length, 6, reason: reason);
          expect(inBlock.where((q) => q.type == QuestionType.single).length, 4, reason: reason);
          expect(inBlock.where((q) => q.type == QuestionType.multiple).length, 1, reason: reason);
          expect(inBlock.where((q) => q.type == QuestionType.open).length, 1, reason: reason);
        }
      }
    });

    test('perguntas com opções têm 4 opções diferentes', () {
      for (final question in placementQuestions) {
        if (question.type == QuestionType.open) continue;

        expect(question.options.length, 4, reason: question.prompt);
        expect(question.options.toSet().length, 4, reason: question.prompt);
      }
    });

    test('escolha única tem uma resposta válida', () {
      for (final question in placementQuestions) {
        if (question.type != QuestionType.single) continue;

        expect(question.correctIndex, inInclusiveRange(0, 3), reason: question.prompt);
      }
    });

    test('múltipla escolha tem pelo menos 2 respostas certas, válidas e sem repetição', () {
      for (final question in placementQuestions) {
        if (question.type != QuestionType.multiple) continue;

        final indexes = question.correctIndexes;
        expect(indexes.length, greaterThanOrEqualTo(2), reason: question.prompt);
        expect(indexes.toSet().length, indexes.length, reason: question.prompt);
        expect(indexes.every((i) => i >= 0 && i < 4), isTrue, reason: question.prompt);
      }
    });

    test('resposta aberta tem respostas aceitas e reconhece a primeira delas', () {
      for (final question in placementQuestions) {
        if (question.type != QuestionType.open) continue;

        expect(question.acceptedAnswers, isNotEmpty, reason: question.prompt);
        expect(test_.isCorrect(question, question.acceptedAnswers.first), isTrue,
            reason: question.prompt);
      }
    });

    test('as perguntas começam pelo 1º terço', () {
      expect(questions.first.block, 1);
      expect(questions.last.block, 2);
    });
  });

  group('resultado', () {
    test('acertar tudo dá Avançado', () {
      final level = test_.levelFrom(questions, answer(rightInBlock1: 6, rightInBlock2: 6));

      expect(level, SkillLevel.advanced);
    });

    test('passar só no 1º terço dá Intermediário', () {
      final level = test_.levelFrom(questions, answer(rightInBlock1: 6, rightInBlock2: 2));

      expect(level, SkillLevel.intermediate);
    });

    test('errar uma pergunta ainda passa no terço', () {
      final level = test_.levelFrom(questions, answer(rightInBlock1: 5, rightInBlock2: 0));

      expect(level, SkillLevel.intermediate);
    });

    test('acertar o 2º terço sem passar no 1º não pula nada', () {
      final level = test_.levelFrom(questions, answer(rightInBlock1: 4, rightInBlock2: 6));

      expect(level, SkillLevel.beginner);
    });

    test('"Não sei" conta como erro', () {
      final answers = {for (final question in questions) question: null};

      expect(test_.levelFrom(questions, answers), SkillLevel.beginner);
    });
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

  test('o resultado vira a aula inicial pela mesma regra dos terços', () {
    const calculator = TrailStartCalculator();
    final start = calculator.startAtLevel(mobile, SkillLevel.advanced);

    expect(start.lessonIndex, mobile.lessons.length * 2 ~/ 3);
  });
}