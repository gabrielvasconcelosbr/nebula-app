import 'package:flutter101/services/achievement_service.dart';
import 'package:flutter_test/flutter_test.dart';

Set<String> ids({bool hasProfile = false, int trails = 0, int streak = 0}) {
  return AchievementService.idsFor(
    hasProfile: hasProfile,
    startedTrails: trails,
    bestStreak: streak,
  );
}

void main() {
  group('conquistas', () {
    test('sem nada feito nenhuma conquista está liberada', () {
      expect(ids(), isEmpty);
    });

    test('Metas libera com o perfil definido', () {
      expect(ids(hasProfile: true), {'metas'});
    });

    test('Explorador libera com 3 trilhas iniciadas', () {
      expect(ids(trails: 2), isEmpty);
      expect(ids(trails: 3), {'explorador'});
      expect(ids(trails: 4), {'explorador'});
    });

    test('Foco 100% libera com 3 dias seguidos', () {
      expect(ids(streak: 2), isEmpty);
      expect(ids(streak: 3), {'foco'});
      expect(ids(streak: 10), {'foco'});
    });

    test('as três podem estar liberadas ao mesmo tempo', () {
      expect(ids(hasProfile: true, trails: 3, streak: 3), {'metas', 'explorador', 'foco'});
    });

    test('a descrição de Foco 100% bate com a regra', () {
      final foco = AchievementService.all.firstWhere((item) => item.id == 'foco');

      expect(foco.description, contains('${AchievementService.focusStreakDays} dias'));
    });

    test('toda conquista liberada existe na lista de conquistas', () {
      final all = AchievementService.all.map((item) => item.id).toSet();

      expect(all.containsAll(ids(hasProfile: true, trails: 3, streak: 3)), isTrue);
    });
  });
}