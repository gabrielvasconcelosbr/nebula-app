import 'package:flutter101/data/quiz_questions.dart';
import 'package:flutter101/models/quiz_models.dart';
import 'package:flutter_test/flutter_test.dart';

QuizResult answerAll(int Function(QuizQuestion question) pick) {
  final tracker = QuizScoreTracker();

  for (final question in quizQuestions) {
    tracker.addOption(question, question.options[pick(question)]);
  }

  return QuizResult.fromTracker(tracker);
}

void main() {
  group('perguntas do quiz', () {
    test('há exatamente uma pergunta sobre o tempo diário', () {
      expect(quizQuestions.where((q) => q.isTimeQuestion).length, 1);
    });

    test('todas as opções da pergunta de tempo têm minutos', () {
      final question = quizQuestions.firstWhere((q) => q.isTimeQuestion);

      for (final option in question.options) {
        expect(option.minutes, isNotNull, reason: option.label);
        expect(option.minutes, greaterThan(0), reason: option.label);
      }
    });

    test('os minutos crescem de uma opção para a seguinte', () {
      final question = quizQuestions.firstWhere((q) => q.isTimeQuestion);
      final minutes = question.options.map((o) => o.minutes!).toList();

      expect(minutes, [30, 60, 120]);
    });

    test('só a pergunta de tempo tem minutos', () {
      for (final question in quizQuestions.where((q) => !q.isTimeQuestion)) {
        for (final option in question.options) {
          expect(option.minutes, isNull, reason: option.label);
        }
      }
    });

    test('há exatamente uma pergunta de humor', () {
      expect(quizQuestions.where((q) => q.isMoodQuestion).length, 1);
    });
  });

  group('resultado do quiz', () {
    test('escolher a primeira opção grava 30 minutos', () {
      final result = answerAll((question) => 0);

      expect(result.dailyMinutes, 30);
      expect(result.dailyTimeLabel, '30min');
    });

    test('escolher a segunda opção grava 1 hora', () {
      final result = answerAll((question) => question.options.length > 1 ? 1 : 0);

      expect(result.dailyMinutes, 60);
      expect(result.dailyTimeLabel, '1h');
    });

    test('escolher a terceira opção grava 2 horas ou mais', () {
      final result = answerAll((question) => question.options.length > 2 ? 2 : 0);

      expect(result.dailyMinutes, 120);
      expect(result.dailyTimeLabel, '2h+');
    });

    test('o tempo sobrevive ao salvar e carregar o resultado', () {
      final result = answerAll((question) => 0);
      final loaded = QuizResult.fromJson(result.toJson());

      expect(loaded.dailyMinutes, 30);
    });
  });
}
