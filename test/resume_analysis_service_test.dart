import 'package:flutter101/models/picked_resume.dart';
import 'package:flutter101/services/resume_analysis_service.dart';
import 'package:flutter_test/flutter_test.dart';

const PickedResume file = PickedResume(name: 'cv.pdf', sizeBytes: 1000);

void main() {
  group('MockResumeAnalysisService', () {
    test('emite progresso crescente e termina com o resultado', () async {
      const service = MockResumeAnalysisService(tick: Duration.zero, ticks: 10);
      final updates = await service.analyze(file).toList();

      expect(updates.length, 11);

      for (int i = 1; i < updates.length; i++) {
        expect(updates[i].progress, greaterThanOrEqualTo(updates[i - 1].progress));
        expect(updates[i].stepIndex, greaterThanOrEqualTo(updates[i - 1].stepIndex));
      }

      expect(updates.first.progress, 0);
      expect(updates.last.progress, 1);
      expect(updates.last.isDone, isTrue);
      expect(updates.last.stepIndex, 2);
      expect(updates.last.result!.skills, isNotEmpty);
    });

    test('só a última atualização traz o resultado', () async {
      const service = MockResumeAnalysisService(tick: Duration.zero, ticks: 8);
      final updates = await service.analyze(file).toList();

      expect(updates.where((u) => u.isDone).length, 1);
      expect(updates.last.isDone, isTrue);
    });

    test('os passos ficam entre 0 e 2', () async {
      const service = MockResumeAnalysisService(tick: Duration.zero, ticks: 20);
      final updates = await service.analyze(file).toList();

      expect(updates.every((u) => u.stepIndex >= 0 && u.stepIndex <= 2), isTrue);
      expect(updates.map((u) => u.stepIndex).toSet(), {0, 1, 2});
    });

    test('stepFor segue os limites 25% e 80%', () {
      expect(MockResumeAnalysisService.stepFor(0), 0);
      expect(MockResumeAnalysisService.stepFor(0.24), 0);
      expect(MockResumeAnalysisService.stepFor(0.25), 1);
      expect(MockResumeAnalysisService.stepFor(0.79), 1);
      expect(MockResumeAnalysisService.stepFor(0.8), 2);
      expect(MockResumeAnalysisService.stepFor(1), 2);
    });

    test('um erro configurado interrompe o fluxo', () async {
      final service = MockResumeAnalysisService(
        tick: Duration.zero,
        ticks: 10,
        error: StateError('falha de teste'),
      );

      await expectLater(service.analyze(file).toList(), throwsA(isA<StateError>()));
    });

    test('cancelar no meio não traz o resultado', () async {
      const service = MockResumeAnalysisService(tick: Duration.zero, ticks: 10);
      final updates = await service.analyze(file).take(3).toList();

      expect(updates.length, 3);
      expect(updates.any((u) => u.isDone), isFalse);
    });

    test('o serviço padrão do app é o simulado', () {
      expect(ResumeAnalysisService.instance, isA<MockResumeAnalysisService>());
    });
  });

  group('sampleResumeProfile', () {
    test('tem as 9 categorias, 3 destaques e nível intermediário', () {
      final profile = sampleResumeProfile();

      expect(profile.byCategory.length, 9);
      expect(profile.highlightedCount, 3);
      expect(profile.focusAreas.length, 3);
    });

    test('os nomes das habilidades não se repetem', () {
      final keys = sampleResumeProfile().skills.map((s) => s.key).toList();

      expect(keys.toSet().length, keys.length);
    });

    test('todo domínio fica entre 1 e 4', () {
      for (final skill in sampleResumeProfile().skills) {
        expect(skill.proficiency, inInclusiveRange(1, 4), reason: skill.name);
      }
    });
  });
}
