import 'dart:convert';
import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/services/daily_blocks_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final store = DailyBlocksStore.instance;
  var today = DateTime(2026, 11, 11, 10);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    today = DateTime(2026, 11, 11, 10);
    store.uidOverride = 'user-a';
    store.clock = () => today;
    store.reset();
  });

  tearDown(() {
    store.uidOverride = null;
    store.clock = DateTime.now;
    store.reset();
  });

  group('respostas', () {
    test('começa sem respostas e sem sequência', () async {
      await store.ensureLoaded();

      expect(store.todayAnswers, isEmpty);
      expect(store.streak, 0);
    });

    test('registra a resposta e a lembra', () async {
      await store.recordAnswer('ux-ex-1', true);
      await store.recordAnswer('ux-ex-2', false);

      expect(store.todayAnswers, {'ux-ex-1': true, 'ux-ex-2': false});
    });

    test('a primeira resposta vale', () async {
      await store.recordAnswer('ux-ex-1', true);
      await store.recordAnswer('ux-ex-1', false);

      expect(store.todayAnswers['ux-ex-1'], isTrue);
    });

    test('as respostas persistem depois de recarregar', () async {
      await store.recordAnswer('ux-ex-1', true);

      store.reset();
      await store.ensureLoaded();

      expect(store.todayAnswers['ux-ex-1'], isTrue);
    });

    test('respostas de ontem não contam hoje', () async {
      await store.recordAnswer('ux-ex-1', true);

      today = DateTime(2026, 11, 12, 9);

      expect(store.todayAnswers, isEmpty);
    });

    test('responder em um novo dia começa do zero', () async {
      await store.recordAnswer('ux-ex-1', true);

      today = DateTime(2026, 11, 12, 9);
      await store.recordAnswer('ux-ex-2', false);

      expect(store.todayAnswers, {'ux-ex-2': false});
    });

    test('responder antes de carregar não apaga o que já estava salvo', () async {
      SharedPreferences.setMockInitialValues({
        'daily_blocks_user-a': jsonEncode({
          'day': '2026-11-11',
          'answers': {'ux-ex-1': true},
          'active': ['2026-11-10'],
        }),
      });
      store.reset();

      await store.recordAnswer('ux-ex-2', true);

      expect(store.todayAnswers, {'ux-ex-1': true, 'ux-ex-2': true});
      expect(store.isActiveDay(DateTime(2026, 11, 10)), isTrue);
    });

    test('dados salvos corrompidos são ignorados', () async {
      SharedPreferences.setMockInitialValues({
        'daily_blocks_user-a': 'isso não é json',
      });
      store.reset();

      await store.ensureLoaded();

      expect(store.todayAnswers, isEmpty);
      expect(store.streak, 0);
    });

    test('avisa os ouvintes ao responder', () async {
      var calls = 0;
      void listener() => calls++;

      store.addListener(listener);
      await store.ensureLoaded();
      final before = calls;

      await store.recordAnswer('ux-ex-1', true);
      store.removeListener(listener);

      expect(calls, greaterThan(before));
    });
  });

  group('sequência', () {
    test('responder sem concluir o bloco não marca o dia', () async {
      await store.recordAnswer('ux-ex-1', true);

      expect(store.isActiveDay(today), isFalse);
      expect(store.streak, 0);
    });

    test('concluir um bloco marca o dia como ativo', () async {
      await store.recordAnswer('ux-ex-1', true, completesBlock: true);

      expect(store.isActiveDay(today), isTrue);
      expect(store.streak, 1);
    });

    test('dias seguidos formam a sequência', () async {
      await store.recordAnswer('a', true, completesBlock: true);

      today = DateTime(2026, 11, 12, 10);
      await store.recordAnswer('b', true, completesBlock: true);

      expect(store.streak, 2);
    });

    test('um dia sem atividade ainda mantém a sequência até o fim dele', () async {
      await store.recordAnswer('a', true, completesBlock: true);

      today = DateTime(2026, 11, 12, 10);
      await store.recordAnswer('b', true, completesBlock: true);

      today = DateTime(2026, 11, 13, 10);
      expect(store.streak, 2);

      today = DateTime(2026, 11, 14, 10);
      expect(store.streak, 0);
    });

    test('os dias ativos persistem depois de recarregar', () async {
      await store.recordAnswer('a', true, completesBlock: true);

      store.reset();
      await store.ensureLoaded();

      expect(store.isActiveDay(today), isTrue);
      expect(store.streak, 1);
    });
  });

  group('XP e nível', () {
    test('começa com 0 XP no nível 1', () async {
      await store.ensureLoaded();

      expect(store.totalXp, 0);
      expect(store.level.level, 1);
    });

    test('resposta certa soma 10 XP e errada não soma', () async {
      await store.recordAnswer('ux-ex-1', true);
      await store.recordAnswer('ux-ex-2', false);

      expect(store.totalXp, 10);
    });

    test('responder de novo o mesmo exercício não soma de novo', () async {
      await store.recordAnswer('ux-ex-1', true);
      await store.recordAnswer('ux-ex-1', true);

      expect(store.totalXp, 10);
    });

    test('o XP acumula entre os dias', () async {
      await store.recordAnswer('a', true);

      today = DateTime(2026, 11, 12, 10);
      await store.recordAnswer('b', true);
      await store.recordAnswer('c', true);

      expect(store.totalXp, 30);
    });

    test('o XP persiste depois de recarregar', () async {
      await store.recordAnswer('a', true);
      await store.recordAnswer('b', true);

      store.reset();
      await store.ensureLoaded();

      expect(store.totalXp, 20);
    });

    test('subir de nível acontece em 100 XP', () async {
      for (var i = 0; i < 9; i++) {
        await store.recordAnswer('e$i', true);
      }

      expect(store.level.level, 1);
      expect(store.level.xpIntoLevel, 90);

      await store.recordAnswer('e9', true);

      expect(store.level.level, 2);
      expect(store.level.xpIntoLevel, 0);
    });

    test('dados antigos sem XP usam as respostas certas já salvas', () async {
      SharedPreferences.setMockInitialValues({
        'daily_blocks_user-a': jsonEncode({
          'day': '2026-11-11',
          'answers': {'a': true, 'b': false, 'c': true},
          'active': <String>[],
        }),
      });
      store.reset();

      await store.ensureLoaded();

      expect(store.totalXp, 20);
    });

    test('deleteLocalData zera o XP', () async {
      await store.recordAnswer('a', true);

      await store.deleteLocalData('user-a');
      await store.ensureLoaded();

      expect(store.totalXp, 0);
    });

    test('cada conta tem o seu XP', () async {
      await store.recordAnswer('a', true);

      store.uidOverride = 'user-b';
      await store.ensureLoaded();
      expect(store.totalXp, 0);

      store.uidOverride = 'user-a';
      await store.ensureLoaded();
      expect(store.totalXp, 10);
    });
  });

  group('melhor sequência', () {
    test('acompanha a sequência atual', () async {
      await store.recordAnswer('a', true, completesBlock: true);

      expect(store.bestStreak, 1);

      today = DateTime(2026, 11, 12, 10);
      await store.recordAnswer('b', true, completesBlock: true);

      expect(store.bestStreak, 2);
    });

    test('continua guardada depois que a sequência quebra', () async {
      await store.recordAnswer('a', true, completesBlock: true);

      today = DateTime(2026, 11, 12, 10);
      await store.recordAnswer('b', true, completesBlock: true);

      today = DateTime(2026, 11, 13, 10);
      await store.recordAnswer('c', true, completesBlock: true);

      today = DateTime(2026, 11, 20, 10);

      expect(store.streak, 0);
      expect(store.bestStreak, 3);
    });

    test('persiste depois de recarregar', () async {
      await store.recordAnswer('a', true, completesBlock: true);

      today = DateTime(2026, 11, 12, 10);
      await store.recordAnswer('b', true, completesBlock: true);

      today = DateTime(2026, 11, 25, 10);
      store.reset();
      await store.ensureLoaded();

      expect(store.bestStreak, 2);
    });

    test('dados antigos sem o valor usam a maior sequência dos dias ativos', () async {
      SharedPreferences.setMockInitialValues({
        'daily_blocks_user-a': jsonEncode({
          'day': '2026-11-01',
          'answers': <String, bool>{},
          'active': ['2026-11-01', '2026-11-02', '2026-11-03'],
        }),
      });
      store.reset();

      await store.ensureLoaded();

      expect(store.bestStreak, 3);
    });

    test('responder sem concluir o bloco não aumenta a melhor sequência', () async {
      await store.recordAnswer('a', true);

      expect(store.bestStreak, 0);
    });
  });

  group('plano', () {
    test('usa as respostas de hoje para contar o progresso', () async {
      final ux = trails.firstWhere((trail) => trail.id == 'ux');

      final before = store.planFor(activeTrails: [ux], dailyMinutes: 15);
      expect(before.answeredExercises, 0);

      await store.recordAnswer(before.blocks.first.exercises.first.id, true);

      final after = store.planFor(activeTrails: [ux], dailyMinutes: 15);
      expect(after.answeredExercises, 1);
      expect(after.current?.isStarted, isTrue);
    });
  });

  group('contas e limpeza', () {
    test('cada conta tem os seus dados', () async {
      await store.recordAnswer('ux-ex-1', true, completesBlock: true);

      store.uidOverride = 'user-b';
      await store.ensureLoaded();
      expect(store.todayAnswers, isEmpty);
      expect(store.streak, 0);

      store.uidOverride = 'user-a';
      await store.ensureLoaded();
      expect(store.todayAnswers['ux-ex-1'], isTrue);
      expect(store.streak, 1);
    });

    test('deleteLocalData apaga respostas e sequência da conta', () async {
      await store.recordAnswer('ux-ex-1', true, completesBlock: true);

      await store.deleteLocalData('user-a');
      await store.ensureLoaded();

      expect(store.todayAnswers, isEmpty);
      expect(store.streak, 0);
    });

    test('deleteLocalData de outra conta não mexe na atual', () async {
      await store.recordAnswer('ux-ex-1', true);

      await store.deleteLocalData('user-b');

      expect(store.todayAnswers['ux-ex-1'], isTrue);
    });
  });
}
