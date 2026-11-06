import 'package:flutter101/models/quiz_models.dart';
import 'package:flutter_test/flutter_test.dart';

QuizQuestion _question({
  bool isMood = false,
  bool isTime = false,
  required List<QuizOption> options,
}) {
  return QuizQuestion(
    question: 'pergunta',
    imagePath: 'assets/img/x.png',
    options: options,
    isMoodQuestion: isMood,
    isTimeQuestion: isTime,
  );
}

void main() {
  group('QuizScoreTracker', () {
    test('soma os pesos de cada resposta por trilha', () {
      final tracker = QuizScoreTracker();
      const frontend = QuizOption(
        label: 'Front-End',
        weights: {ContentTrack.frontend: 3},
      );
      const mixed = QuizOption(
        label: 'Misto',
        weights: {ContentTrack.frontend: 1, ContentTrack.backend: 1},
      );
      final question = _question(options: const [frontend, mixed]);

      tracker.addOption(question, frontend);
      tracker.addOption(question, mixed);

      expect(tracker.scores[ContentTrack.frontend], 4);
      expect(tracker.scores[ContentTrack.backend], 1);
      expect(tracker.dominantTrack, ContentTrack.frontend);
    });

    test('a pergunta de humor guarda o texto e nao pontua', () {
      final tracker = QuizScoreTracker();
      const option = QuizOption(
        label: 'Motivado',
        weights: {ContentTrack.backend: 5},
      );
      final question = _question(isMood: true, options: const [option]);

      tracker.addOption(question, option);

      expect(tracker.mood, 'Motivado');
      expect(tracker.scores[ContentTrack.backend], 0);
    });

    test('a pergunta de tempo guarda os minutos e tambem pontua', () {
      final tracker = QuizScoreTracker();
      const option = QuizOption(
        label: '1 hora',
        minutes: 60,
        weights: {ContentTrack.uxui: 2},
      );
      final question = _question(isTime: true, options: const [option]);

      tracker.addOption(question, option);

      expect(tracker.dailyMinutes, 60);
      expect(tracker.scores[ContentTrack.uxui], 2);
    });

    test('em caso de empate vence a primeira trilha da lista', () {
      final tracker = QuizScoreTracker();
      const option = QuizOption(
        label: 'Empate',
        weights: {ContentTrack.backend: 2, ContentTrack.frontend: 2},
      );
      final question = _question(options: const [option]);

      tracker.addOption(question, option);

      expect(tracker.dominantTrack, ContentTrack.frontend);
    });
  });

  group('QuizResult', () {
    test('ida e volta em JSON preserva os dados', () {
      const result = QuizResult(
        dominantTrack: ContentTrack.uxui,
        mood: 'Curioso',
        dailyMinutes: 120,
        scores: {
          ContentTrack.frontend: 1,
          ContentTrack.backend: 0,
          ContentTrack.uxui: 4,
          ContentTrack.softSkills: 2,
          ContentTrack.gestao: 0,
        },
      );

      final restored = QuizResult.fromJson(result.toJson());

      expect(restored.dominantTrack, ContentTrack.uxui);
      expect(restored.mood, 'Curioso');
      expect(restored.dailyMinutes, 120);
      expect(restored.scores[ContentTrack.uxui], 4);
    });

    test('formata o tempo diario', () {
      const base = {ContentTrack.frontend: 0};

      expect(
        const QuizResult(
          dominantTrack: ContentTrack.frontend,
          mood: null,
          scores: base,
          dailyMinutes: 30,
        ).dailyTimeLabel,
        '30min',
      );
      expect(
        const QuizResult(
          dominantTrack: ContentTrack.frontend,
          mood: null,
          scores: base,
          dailyMinutes: 60,
        ).dailyTimeLabel,
        '1h',
      );
      expect(
        const QuizResult(
          dominantTrack: ContentTrack.frontend,
          mood: null,
          scores: base,
          dailyMinutes: 120,
        ).dailyTimeLabel,
        '2h+',
      );
    });
  });
}