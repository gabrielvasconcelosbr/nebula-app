import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/models/trail.dart';
import 'package:flutter101/services/daily_plan.dart';
import 'package:flutter_test/flutter_test.dart';

Trail trailOf(String id) => trails.firstWhere((trail) => trail.id == id);

DailyPlan planOf(
  List<String> ids, {
  int minutes = 60,
  DateTime? date,
  Map<String, bool> answers = const {},
}) {
  return buildDailyPlan(
    date: date ?? DateTime(2026, 11, 11),
    activeTrails: ids.map(trailOf).toList(),
    dailyMinutes: minutes,
    answers: answers,
  );
}

void main() {
  group('buildDailyPlan', () {
    test('sem trilhas em andamento o plano é vazio', () {
      final plan = planOf([]);

      expect(plan.isEmpty, isTrue);
      expect(plan.current, isNull);
      expect(plan.totalExercises, 0);
    });

    test('1 hora de estudo e 3 trilhas dão 3 blocos de 3 exercícios', () {
      final plan = planOf(['ux', 'mobile', 'game']);

      expect(plan.blocks.map((b) => b.total), [3, 3, 3]);
      expect(plan.totalExercises, 9);
      expect(plan.totalMinutes, 15);
    });

    test('1 hora de estudo e 1 trilha dão um bloco limitado ao conteúdo disponível', () {
      final plan = planOf(['ux']);

      expect(plan.blocks.length, 1);
      expect(plan.blocks.first.total, 6);
    });

    test('40 minutos de estudo e 2 trilhas dão 3 exercícios por trilha', () {
      final plan = planOf(['ux', 'api'], minutes: 40);

      expect(plan.blocks.map((b) => b.total), [3, 3]);
    });

    test('1 hora de estudo e 2 trilhas repartem o resto: 5 e 4 exercícios', () {
      final plan = planOf(['ux', 'api']);

      expect(plan.blocks.map((b) => b.total), [5, 4]);
      expect(plan.totalExercises, 9);
      expect(plan.totalMinutes, 15);
    });

    test('o resto da divisão vai para os primeiros blocos', () {
      final plan = planOf(['ux', 'mobile', 'game'], minutes: 68);

      expect(plan.blocks.map((b) => b.total), [4, 3, 3]);
      expect(plan.totalExercises, 10);
    });

    test('pouco tempo nunca deixa um bloco com menos de 3 exercícios', () {
      final plan = planOf(['ux', 'mobile', 'game'], minutes: 5);

      expect(plan.blocks.every((b) => b.total >= 3), isTrue);
    });

    test('muito tempo de estudo limita o dia a 12 exercícios', () {
      final plan = planOf(['ux', 'mobile', 'game'], minutes: 120);

      expect(plan.totalExercises, 12);
      expect(plan.blocks.map((b) => b.total), [4, 4, 4]);
    });

    test('no máximo 3 blocos, mesmo com 4 trilhas ativas', () {
      final plan = planOf(['ux', 'mobile', 'game', 'api']);

      expect(plan.blocks.length, 3);
    });

    test('os exercícios do bloco são da trilha e não se repetem', () {
      final plan = planOf(['ux', 'mobile', 'game', 'api']);

      for (final block in plan.blocks) {
        final ids = block.exercises.map((e) => e.id).toList();

        expect(ids.toSet().length, ids.length);
        expect(block.exercises.every((e) => e.trailId == block.trail.id), isTrue);
      }
    });

    test('o mesmo dia sempre gera os mesmos exercícios', () {
      List<String> idsOf(DailyPlan plan) {
        return plan.blocks.expand((b) => b.exercises).map((e) => e.id).toList();
      }

      final first = planOf(['ux', 'mobile', 'game'], date: DateTime(2026, 11, 11, 8));
      final second = planOf(['ux', 'mobile', 'game'], date: DateTime(2026, 11, 11, 22));

      expect(idsOf(first), idsOf(second));
    });

    test('dias diferentes variam a seleção', () {
      final selections = <String>{};

      for (var day = 1; day <= 14; day++) {
        final plan = planOf(['ux'], date: DateTime(2026, 11, day), minutes: 5);

        selections.add(plan.blocks.first.exercises.map((e) => e.id).join(','));
      }

      expect(selections.length, greaterThan(1));
    });
  });

  group('DailyBlock', () {
    test('conta respondidos, acertos, restantes e XP', () {
      final base = planOf(['ux']).blocks.first;
      final answers = {
        base.exercises[0].id: true,
        base.exercises[1].id: false,
      };
      final block = planOf(['ux'], answers: answers).blocks.first;

      expect(block.answered, 2);
      expect(block.correct, 1);
      expect(block.remaining, block.total - 2);
      expect(block.xp, 10);
      expect(block.isStarted, isTrue);
      expect(block.isCompleted, isFalse);
    });

    test('bloco sem respostas não está iniciado nem concluído', () {
      final block = planOf(['ux']).blocks.first;

      expect(block.isStarted, isFalse);
      expect(block.isCompleted, isFalse);
      expect(block.answered, 0);
    });

    test('bloco com todas as respostas está concluído', () {
      final base = planOf(['ux']).blocks.first;
      final answers = {for (final e in base.exercises) e.id: true};
      final block = planOf(['ux'], answers: answers).blocks.first;

      expect(block.isCompleted, isTrue);
      expect(block.remaining, 0);
      expect(block.remainingMinutes, 0);
      expect(block.xp, block.total * 10);
    });
  });

  group('DailyPlan', () {
    Map<String, bool> answersFor(List<String> trailIds, {required int count}) {
      final base = planOf(['ux', 'mobile', 'game']);
      final answers = <String, bool>{};

      for (final block in base.blocks.where((b) => trailIds.contains(b.trail.id))) {
        for (final exercise in block.exercises.take(count)) {
          answers[exercise.id] = true;
        }
      }

      return answers;
    }

    test('o bloco atual é o primeiro não concluído quando nenhum começou', () {
      final plan = planOf(['ux', 'mobile', 'game']);

      expect(plan.current?.trail.id, 'ux');
      expect(plan.others.map((b) => b.trail.id), ['mobile', 'game']);
    });

    test('o bloco atual prioriza o que já foi começado', () {
      final plan = planOf(
        ['ux', 'mobile', 'game'],
        answers: answersFor(['mobile'], count: 1),
      );

      expect(plan.current?.trail.id, 'mobile');
      expect(plan.others.map((b) => b.trail.id), ['ux', 'game']);
    });

    test('um bloco concluído deixa de ser o atual', () {
      final plan = planOf(
        ['ux', 'mobile', 'game'],
        answers: answersFor(['ux'], count: 3),
      );

      expect(plan.current?.trail.id, 'mobile');
    });

    test('com todos os blocos concluídos não há bloco atual', () {
      final plan = planOf(
        ['ux', 'mobile', 'game'],
        answers: answersFor(['ux', 'mobile', 'game'], count: 3),
      );

      expect(plan.isCompleted, isTrue);
      expect(plan.current, isNull);
      expect(plan.others.length, 3);
    });

    test('os totais somam todos os blocos', () {
      final plan = planOf(
        ['ux', 'mobile', 'game'],
        answers: answersFor(['ux'], count: 2),
      );

      expect(plan.totalExercises, 9);
      expect(plan.answeredExercises, 2);
    });
  });

  group('exercisesBudget', () {
    test('30 minutos de estudo dão 5 exercícios', () {
      expect(exercisesBudget(30), 5);
    });

    test('1 hora de estudo dá 9 exercícios', () {
      expect(exercisesBudget(60), 9);
    });

    test('2 horas de estudo chegam ao limite de 12 exercícios', () {
      expect(exercisesBudget(120), 12);
      expect(exercisesBudget(300), 12);
    });

    test('pouco tempo nunca fica abaixo de 3 exercícios', () {
      expect(exercisesBudget(0), 3);
      expect(exercisesBudget(10), 3);
    });

    test('mais tempo de estudo nunca reduz os exercícios', () {
      var previous = 0;

      for (var minutes = 0; minutes <= 240; minutes += 5) {
        final budget = exercisesBudget(minutes);

        expect(budget, greaterThanOrEqualTo(previous), reason: '$minutes min');
        previous = budget;
      }
    });

    test('as três respostas do quiz dão orçamentos diferentes', () {
      final budgets = {exercisesBudget(30), exercisesBudget(60), exercisesBudget(120)};

      expect(budgets.length, 3);
    });
  });

  group('longestStreak', () {
    test('sem dias a maior sequência é zero', () {
      expect(longestStreak({}), 0);
    });

    test('um dia isolado vale 1', () {
      expect(longestStreak({'2026-11-11'}), 1);
    });

    test('pega a maior sequência entre várias', () {
      final days = {
        '2026-11-01',
        '2026-11-02',
        '2026-11-05',
        '2026-11-06',
        '2026-11-07',
        '2026-11-08',
        '2026-11-20',
      };

      expect(longestStreak(days), 4);
    });

    test('atravessa a virada do mês e do ano', () {
      expect(longestStreak({'2026-11-30', '2026-12-01', '2026-12-02'}), 3);
      expect(longestStreak({'2026-12-31', '2027-01-01'}), 2);
    });

    test('ignora textos que não são datas', () {
      expect(longestStreak({'abc', '2026-11-11'}), 1);
    });
  });

  group('minutesFor', () {
    test('estima cerca de 100 segundos por exercício', () {
      expect(minutesFor(0), 0);
      expect(minutesFor(1), 2);
      expect(minutesFor(3), 5);
      expect(minutesFor(9), 15);
    });
  });

  group('dayKey', () {
    test('formata com zeros à esquerda', () {
      expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
      expect(dayKey(DateTime(2026, 11, 11, 23, 59)), '2026-11-11');
    });
  });

  group('computeStreak', () {
    final today = DateTime(2026, 11, 11, 15);

    test('sem dias ativos a sequência é zero', () {
      expect(computeStreak({}, today), 0);
    });

    test('só hoje conta um dia', () {
      expect(computeStreak({'2026-11-11'}, today), 1);
    });

    test('dias seguidos até hoje somam', () {
      expect(computeStreak({'2026-11-09', '2026-11-10', '2026-11-11'}, today), 3);
    });

    test('se hoje ainda não foi feito, ontem mantém a sequência', () {
      expect(computeStreak({'2026-11-09', '2026-11-10'}, today), 2);
    });

    test('um buraco quebra a sequência', () {
      expect(computeStreak({'2026-11-09', '2026-11-11'}, today), 1);
    });

    test('sem hoje nem ontem a sequência zera', () {
      expect(computeStreak({'2026-11-08', '2026-11-09'}, today), 0);
    });

    test('atravessa a virada do mês', () {
      final first = DateTime(2026, 12, 1);

      expect(computeStreak({'2026-11-29', '2026-11-30', '2026-12-01'}, first), 3);
    });
  });

  group('streakLabel', () {
    test('descreve a sequência em palavras', () {
      expect(streakLabel(0), 'Estude hoje para começar');
      expect(streakLabel(1), '1 dia seguido');
      expect(streakLabel(2), '2 dias seguidos');
      expect(streakLabel(10), '10 dias seguidos');
    });
  });

  group('weekDays', () {
    test('a semana começa no domingo e tem 7 dias', () {
      final days = weekDays(DateTime(2026, 11, 11));

      expect(days.length, 7);
      expect(dayKey(days.first), '2026-11-08');
      expect(dayKey(days.last), '2026-11-14');
      expect(days.first.weekday, DateTime.sunday);
    });

    test('num domingo a semana começa no próprio dia', () {
      final days = weekDays(DateTime(2026, 11, 8));

      expect(dayKey(days.first), '2026-11-08');
    });

    test('atravessa a virada do mês', () {
      final days = weekDays(DateTime(2026, 12, 1));

      expect(dayKey(days.first), '2026-11-29');
      expect(dayKey(days.last), '2026-12-05');
    });
  });
}
