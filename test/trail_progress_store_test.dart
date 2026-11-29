import 'dart:convert';
import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/services/trail_progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final store = TrailProgressStore.instance;
  final ux = trails.firstWhere((trail) => trail.id == 'ux');
  final mobile = trails.firstWhere((trail) => trail.id == 'mobile');
  var now = DateTime(2026, 11, 11, 10);

  int stamp(DateTime date) => date.millisecondsSinceEpoch;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 11, 11, 10);
    store.uidOverride = 'user-a';
    store.clock = () => now;
    store.reset();
  });

  tearDown(() {
    store.uidOverride = null;
    store.clock = DateTime.now;
    store.reset();
  });

  group('início e atividade', () {
    test('começa sem trilhas iniciadas nem em andamento', () async {
      await store.ensureLoaded();

      expect(store.startedCount, 0);
      expect(store.inProgress(trails), isEmpty);
    });

    test('iniciar marca a trilha e registra a atividade', () async {
      await store.start('ux');

      expect(store.isStarted('ux'), isTrue);
      expect(store.lastActivityOf('ux'), stamp(now));
    });

    test('iniciar de novo atualiza a atividade sem duplicar a trilha', () async {
      await store.start('ux');

      now = DateTime(2026, 11, 11, 18);
      await store.start('ux');

      expect(store.startedCount, 1);
      expect(store.lastActivityOf('ux'), stamp(now));
    });

    test('marcar uma aula inicia a trilha e atualiza a atividade', () async {
      await store.setLessonDone(ux, ux.lessons.first, true);

      expect(store.isStarted('ux'), isTrue);
      expect(store.isLessonDone(ux.lessons.first.id), isTrue);
      expect(store.lastActivityOf('ux'), stamp(now));
    });

    test('trilha nunca usada tem atividade zero', () async {
      await store.ensureLoaded();

      expect(store.lastActivityOf('api'), 0);
    });
  });

  group('trilhas em andamento', () {
    test('a mais recente vem primeiro', () async {
      await store.start('ux');

      now = DateTime(2026, 11, 11, 11);
      await store.start('mobile');

      expect(store.inProgress(trails).map((t) => t.id), ['mobile', 'ux']);

      now = DateTime(2026, 11, 11, 12);
      await store.setLessonDone(ux, ux.lessons.first, true);

      expect(store.inProgress(trails).map((t) => t.id), ['ux', 'mobile']);
    });

    test('uma trilha concluída sai da lista', () async {
      for (final lesson in ux.lessons) {
        await store.setLessonDone(ux, lesson, true);
      }

      expect(store.isCompleted(ux), isTrue);
      expect(store.inProgress(trails), isEmpty);
    });

    test('desmarcar uma aula devolve a trilha à lista', () async {
      for (final lesson in ux.lessons) {
        await store.setLessonDone(ux, lesson, true);
      }

      await store.setLessonDone(ux, ux.lessons.last, false);

      expect(store.inProgress(trails).map((t) => t.id), ['ux']);
    });

    test('trilha nunca iniciada não aparece', () async {
      await store.start('ux');

      expect(store.inProgress(trails).map((t) => t.id), ['ux']);
    });
  });

  group('persistência', () {
    test('iniciadas, aulas e atividade voltam depois de recarregar', () async {
      await store.start('mobile');
      await store.setLessonDone(ux, ux.lessons.first, true);

      store.reset();
      await store.ensureLoaded();

      expect(store.isStarted('mobile'), isTrue);
      expect(store.isStarted('ux'), isTrue);
      expect(store.isLessonDone(ux.lessons.first.id), isTrue);
      expect(store.lastActivityOf('ux'), stamp(now));
    });

    test('dados antigos sem atividade carregam normalmente', () async {
      SharedPreferences.setMockInitialValues({
        'trails_progress_user-a': jsonEncode({
          'started': ['ux'],
          'done': [ux.lessons.first.id],
        }),
      });
      store.reset();

      await store.ensureLoaded();

      expect(store.isStarted('ux'), isTrue);
      expect(store.isLessonDone(ux.lessons.first.id), isTrue);
      expect(store.lastActivityOf('ux'), 0);
    });

    test('dados salvos corrompidos são ignorados', () async {
      SharedPreferences.setMockInitialValues({
        'trails_progress_user-a': 'isso não é json',
      });
      store.reset();

      await store.ensureLoaded();

      expect(store.startedCount, 0);
    });

    test('iniciar antes de carregar não apaga o que já estava salvo', () async {
      SharedPreferences.setMockInitialValues({
        'trails_progress_user-a': jsonEncode({
          'started': ['ux'],
          'done': [ux.lessons.first.id],
        }),
      });
      store.reset();

      await store.start('mobile');

      expect(store.isStarted('ux'), isTrue);
      expect(store.isStarted('mobile'), isTrue);
      expect(store.isLessonDone(ux.lessons.first.id), isTrue);
    });

    test('avisa os ouvintes ao iniciar', () async {
      var calls = 0;
      void listener() => calls++;

      store.addListener(listener);
      await store.ensureLoaded();
      final before = calls;

      await store.start('ux');
      store.removeListener(listener);

      expect(calls, greaterThan(before));
    });
  });

  group('contas e limpeza', () {
    test('cada conta tem o seu progresso', () async {
      await store.start('ux');

      store.uidOverride = 'user-b';
      await store.ensureLoaded();
      expect(store.startedCount, 0);

      store.uidOverride = 'user-a';
      await store.ensureLoaded();
      expect(store.isStarted('ux'), isTrue);
    });

    test('deleteLocalData apaga o progresso da conta', () async {
      await store.setLessonDone(ux, ux.lessons.first, true);

      await store.deleteLocalData('user-a');
      await store.ensureLoaded();

      expect(store.startedCount, 0);
      expect(store.isLessonDone(ux.lessons.first.id), isFalse);
    });

    test('deleteLocalData de outra conta não mexe na atual', () async {
      await store.start('ux');

      await store.deleteLocalData('user-b');

      expect(store.isStarted('ux'), isTrue);
    });
  });

  group('contagem', () {
    test('doneCount e progress acompanham as aulas marcadas', () async {
      await store.setLessonDone(mobile, mobile.lessons[0], true);
      await store.setLessonDone(mobile, mobile.lessons[1], true);

      expect(store.doneCount(mobile), 2);
      expect(store.progress(mobile), closeTo(2 / mobile.lessons.length, 0.0001));
    });
  });

    group('aulas puladas pelo perfil', () {
    test('marca as primeiras aulas como concluídas de uma vez', () async {
      await store.skipFirstLessons(mobile, 3);

      expect(store.isStarted('mobile'), isTrue);
      expect(
        mobile.lessons.take(3).every((lesson) => store.isLessonDone(lesson.id)),
        isTrue,
      );
      expect(store.isLessonDone(mobile.lessons[3].id), isFalse);
    });

    test('pular zero aulas só inicia a trilha', () async {
      await store.skipFirstLessons(mobile, 0);

      expect(store.isStarted('mobile'), isTrue);
      expect(store.isLessonDone(mobile.lessons.first.id), isFalse);
    });
  });
}
