import 'package:flutter101/data/soft_skills_data.dart';
import 'package:flutter101/models/soft_skill.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('soft skills', () {
    test('os ids dos cursos são únicos', () {
      final ids = softSkills.map((item) => item.id).toSet();

      expect(ids.length, softSkills.length);
    });

    test('os ids dos módulos são únicos entre todos os cursos', () {
      final ids = softSkills
          .expand((item) => item.modules)
          .map((module) => module.id)
          .toList();

      expect(ids.toSet().length, ids.length);
    });

    test('há três cards recomendados', () {
      expect(softSkills.where((item) => item.featured).length, 3);
    });

    test('todo curso tem textos e ao menos um módulo', () {
      for (final item in softSkills) {
        expect(item.title, isNotEmpty, reason: item.id);
        expect(item.description, isNotEmpty, reason: item.id);
        expect(item.modules, isNotEmpty, reason: item.id);

        for (final module in item.modules) {
          expect(module.title, isNotEmpty, reason: module.id);
          expect(module.seconds, greaterThan(0), reason: module.id);
        }
      }
    });

    test('Comunicação Corporativa tem seis módulos e dura 26:55', () {
      final item = softSkills.firstWhere(
        (item) => item.id == 'comunicacao-corporativa',
      );

      expect(item.modules.length, 6);
      expect(item.totalSeconds, 1615);
      expect(item.durationLabel, '26:55');
    });
  });

  group('formatSoftSkillDuration', () {
    test('formata minutos e segundos', () {
      expect(formatSoftSkillDuration(0), '0:00');
      expect(formatSoftSkillDuration(65), '1:05');
      expect(formatSoftSkillDuration(1615), '26:55');
    });

    test('formata horas quando passa de 60 minutos', () {
      expect(formatSoftSkillDuration(3600), '1:00:00');
      expect(formatSoftSkillDuration(3725), '1:02:05');
    });

    test('o módulo usa o mesmo formato', () {
      const module = SoftSkillModule(id: 'x', title: 'X', seconds: 250);

      expect(module.durationLabel, '4:10');
    });
  });

  group('featuredSoftSkills', () {
    test('sem filtro devolve os três cards na ordem dos dados', () {
      final ids = featuredSoftSkills().map((item) => item.id).toList();

      expect(ids, ['linkedin-portfolio', 'rota-carreira', 'networking']);
    });

    test('com filtro devolve só os que passam', () {
      final ids = featuredSoftSkills(where: (item) => item.id == 'networking')
          .map((item) => item.id)
          .toList();

      expect(ids, ['networking']);
    });

    test('filtro que nada aceita devolve lista vazia', () {
      expect(featuredSoftSkills(where: (item) => false), isEmpty);
    });

    test('nunca inclui o curso que não é recomendado', () {
      final ids = featuredSoftSkills().map((item) => item.id);

      expect(ids, isNot(contains('comunicacao-corporativa')));
    });
  });
}