import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter101/data/soft_skills_data.dart';
import 'package:flutter101/models/soft_skill.dart';
import 'package:flutter101/services/soft_skill_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final store = SoftSkillStore.instance;
  final skill = softSkills.firstWhere((item) => item.id == 'comunicacao-corporativa');
  final other = softSkills.firstWhere((item) => item.id == 'networking');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store.uidOverride = 'user-a';
    store.reset();
  });

  tearDown(() {
    store.uidOverride = null;
    store.reset();
  });

  group('favoritos', () {
    test('começa sem favoritos', () async {
      await store.ensureLoaded();

      expect(store.isFavorite('networking'), isFalse);
    });

    test('favorita e desfavorita', () async {
      await store.toggleFavorite('networking');
      expect(store.isFavorite('networking'), isTrue);

      await store.toggleFavorite('networking');
      expect(store.isFavorite('networking'), isFalse);
    });

    test('os favoritos persistem depois de recarregar', () async {
      await store.toggleFavorite('rota-carreira');

      store.reset();
      await store.ensureLoaded();

      expect(store.isFavorite('rota-carreira'), isTrue);
    });

    test('cada conta tem os seus favoritos', () async {
      await store.toggleFavorite('networking');

      store.uidOverride = 'user-b';
      await store.ensureLoaded();
      expect(store.isFavorite('networking'), isFalse);

      store.uidOverride = 'user-a';
      await store.ensureLoaded();
      expect(store.isFavorite('networking'), isTrue);
    });

    test('favoritar antes de carregar não apaga os já salvos', () async {
      SharedPreferences.setMockInitialValues({
        'softskills_favorites_user-a': ['networking'],
      });
      store.reset();

      await store.toggleFavorite('rota-carreira');

      expect(store.isFavorite('networking'), isTrue);
      expect(store.isFavorite('rota-carreira'), isTrue);
    });

    test('avisa os ouvintes ao favoritar', () async {
      var calls = 0;
      void listener() => calls++;

      store.addListener(listener);
      await store.ensureLoaded();
      final before = calls;

      await store.toggleFavorite('networking');
      store.removeListener(listener);

      expect(calls, greaterThan(before));
    });
  });

  group('progresso', () {
    test('começa sem progresso e sem cursos em andamento', () async {
      await store.ensureLoaded();

      expect(store.progress(skill), 0);
      expect(store.isStarted(skill.id), isFalse);
      expect(store.inProgress(softSkills), isEmpty);
      expect(store.completed(softSkills), isEmpty);
    });

    test('começar um curso o coloca em andamento com 0%', () async {
      await store.start(skill.id);

      expect(store.isStarted(skill.id), isTrue);
      expect(store.progress(skill), 0);
      expect(store.inProgress(softSkills).map((item) => item.id), [skill.id]);
    });

    test('concluir um módulo inicia o curso e calcula o progresso', () async {
      await store.setModuleDone(skill, skill.modules[0], true);

      expect(store.isStarted(skill.id), isTrue);
      expect(store.isModuleDone(skill.modules[0].id), isTrue);
      expect(store.doneCount(skill), 1);
      expect(store.progress(skill), closeTo(1 / 6, 0.0001));
    });

    test('desmarcar um módulo reduz o progresso e mantém o curso iniciado', () async {
      await store.setModuleDone(skill, skill.modules[0], true);
      await store.setModuleDone(skill, skill.modules[0], false);

      expect(store.doneCount(skill), 0);
      expect(store.isStarted(skill.id), isTrue);
    });

    test('concluir todos os módulos move o curso para concluídos', () async {
      for (final module in skill.modules) {
        await store.setModuleDone(skill, module, true);
      }

      expect(store.isCompleted(skill), isTrue);
      expect(store.progress(skill), 1);
      expect(store.inProgress(softSkills), isEmpty);
      expect(store.completed(softSkills).map((item) => item.id), [skill.id]);
    });

    test('o progresso de um curso não afeta os outros', () async {
      await store.setModuleDone(skill, skill.modules[0], true);

      expect(store.progress(other), 0);
      expect(store.isStarted(other.id), isFalse);
    });

    test('o progresso persiste depois de recarregar', () async {
      await store.setModuleDone(skill, skill.modules[0], true);
      await store.setModuleDone(skill, skill.modules[1], true);

      store.reset();
      await store.ensureLoaded();

      expect(store.doneCount(skill), 2);
      expect(store.isStarted(skill.id), isTrue);
    });

    test('cada conta tem o seu progresso', () async {
      await store.setModuleDone(skill, skill.modules[0], true);

      store.uidOverride = 'user-b';
      await store.ensureLoaded();
      expect(store.progress(skill), 0);
      expect(store.inProgress(softSkills), isEmpty);

      store.uidOverride = 'user-a';
      await store.ensureLoaded();
      expect(store.doneCount(skill), 1);
    });

    test('concluir antes de carregar não apaga o progresso salvo', () async {
      SharedPreferences.setMockInitialValues({
        'softskills_progress_user-a': jsonEncode({
          'started': [skill.id],
          'done': [skill.modules[0].id],
        }),
      });
      store.reset();

      await store.setModuleDone(skill, skill.modules[1], true);

      expect(store.isModuleDone(skill.modules[0].id), isTrue);
      expect(store.isModuleDone(skill.modules[1].id), isTrue);
    });

    test('dados salvos corrompidos são ignorados', () async {
      SharedPreferences.setMockInitialValues({
        'softskills_progress_user-a': 'isso não é json',
      });
      store.reset();

      await store.ensureLoaded();

      expect(store.progress(skill), 0);
      expect(store.inProgress(softSkills), isEmpty);
    });

    test('curso sem módulos tem progresso zero e nunca está concluído', () async {
      const empty = SoftSkill(
        id: 'vazio',
        title: 'Vazio',
        description: 'Sem módulos',
        cardAsset: 'x.png',
        icon: Icons.circle,
        modules: [],
      );

      expect(store.progress(empty), 0);
      expect(store.isCompleted(empty), isFalse);
    });
  });

  group('limpeza', () {
    test('deleteLocalData apaga favoritos e progresso da conta', () async {
      await store.toggleFavorite('networking');
      await store.setModuleDone(skill, skill.modules[0], true);

      await store.deleteLocalData('user-a');
      await store.ensureLoaded();

      expect(store.isFavorite('networking'), isFalse);
      expect(store.progress(skill), 0);
      expect(store.isStarted(skill.id), isFalse);
    });

    test('deleteLocalData de outra conta não mexe na atual', () async {
      await store.setModuleDone(skill, skill.modules[0], true);

      await store.deleteLocalData('user-b');

      expect(store.doneCount(skill), 1);
    });
  });
}