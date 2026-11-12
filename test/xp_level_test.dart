import 'package:flutter101/services/xp_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('xpCostOfLevel', () {
    test('o custo cresce 50 XP a cada nível', () {
      expect(xpCostOfLevel(1), 100);
      expect(xpCostOfLevel(2), 150);
      expect(xpCostOfLevel(3), 200);
      expect(xpCostOfLevel(10), 550);
    });
  });

  group('levelFor', () {
    test('sem XP está no nível 1', () {
      final progress = levelFor(0);

      expect(progress.level, 1);
      expect(progress.xpIntoLevel, 0);
      expect(progress.levelCost, 100);
      expect(progress.xpRemaining, 100);
      expect(progress.fraction, 0);
    });

    test('30 XP continua no nível 1 e faltam 70', () {
      final progress = levelFor(30);

      expect(progress.level, 1);
      expect(progress.xpIntoLevel, 30);
      expect(progress.xpRemaining, 70);
      expect(progress.fraction, closeTo(0.3, 0.0001));
    });

    test('99 XP ainda é nível 1', () {
      expect(levelFor(99).level, 1);
      expect(levelFor(99).xpRemaining, 1);
    });

    test('100 XP vira o nível 2 com a barra zerada', () {
      final progress = levelFor(100);

      expect(progress.level, 2);
      expect(progress.xpIntoLevel, 0);
      expect(progress.levelCost, 150);
    });

    test('249 XP é o fim do nível 2 e 250 XP começa o nível 3', () {
      expect(levelFor(249).level, 2);
      expect(levelFor(249).xpIntoLevel, 149);
      expect(levelFor(250).level, 3);
      expect(levelFor(250).xpIntoLevel, 0);
      expect(levelFor(250).levelCost, 200);
    });

    test('XP negativo é tratado como zero', () {
      expect(levelFor(-50).level, 1);
      expect(levelFor(-50).xpIntoLevel, 0);
    });

    test('mais XP nunca reduz o nível', () {
      var previous = 1;

      for (var xp = 0; xp <= 3000; xp += 10) {
        final level = levelFor(xp).level;

        expect(level, greaterThanOrEqualTo(previous), reason: '$xp XP');
        previous = level;
      }
    });

    test('a fração fica sempre entre 0 e 1', () {
      for (var xp = 0; xp <= 3000; xp += 7) {
        final fraction = levelFor(xp).fraction;

        expect(fraction, inInclusiveRange(0.0, 1.0), reason: '$xp XP');
      }
    });
  });
}
