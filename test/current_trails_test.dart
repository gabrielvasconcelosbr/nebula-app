import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/models/trail.dart';
import 'package:flutter101/services/current_trails.dart';
import 'package:flutter_test/flutter_test.dart';

Trail trailOf(String id) => trails.firstWhere((trail) => trail.id == id);

List<String> ids(List<Trail> list) => list.map((trail) => trail.id).toList();

void main() {
  group('currentTrails', () {
    test('devolve só as trilhas ativas', () {
      final result = currentTrails(
        trails,
        isActive: (trail) => trail.id == 'ux' || trail.id == 'game',
        lastActivity: (id) => 0,
      );

      expect(ids(result), ['ux', 'game']);
    });

    test('a trilha com atividade mais recente vem primeiro', () {
      final activity = {'ux': 100, 'mobile': 300, 'game': 200};

      final result = currentTrails(
        trails,
        isActive: (trail) => activity.containsKey(trail.id),
        lastActivity: (id) => activity[id] ?? 0,
      );

      expect(ids(result), ['mobile', 'game', 'ux']);
    });

    test('trilhas sem atividade registrada ficam depois das que têm', () {
      final result = currentTrails(
        trails,
        isActive: (trail) => trail.id == 'ux' || trail.id == 'api',
        lastActivity: (id) => id == 'api' ? 50 : 0,
      );

      expect(ids(result), ['api', 'ux']);
    });

    test('em empate vale a ordem do catálogo', () {
      final result = currentTrails(
        trails,
        isActive: (trail) => true,
        lastActivity: (id) => 0,
      );

      expect(ids(result), trails.map((trail) => trail.id).toList());
    });

    test('sem trilhas ativas a lista é vazia', () {
      final result = currentTrails(
        trails,
        isActive: (trail) => false,
        lastActivity: (id) => 0,
      );

      expect(result, isEmpty);
    });
  });

  group('nextLesson', () {
    final ux = trailOf('ux');

    test('sem nenhuma aula concluída é a primeira', () {
      final lesson = nextLesson(ux, (id) => false);

      expect(lesson?.id, ux.lessons.first.id);
    });

    test('é a primeira aula ainda não concluída', () {
      final done = {ux.lessons[0].id, ux.lessons[1].id};

      expect(nextLesson(ux, done.contains)?.id, ux.lessons[2].id);
    });

    test('um buraco entre as concluídas aponta para a aula que faltou', () {
      final done = {ux.lessons[0].id, ux.lessons[2].id};

      expect(nextLesson(ux, done.contains)?.id, ux.lessons[1].id);
    });

    test('com tudo concluído não há próxima aula', () {
      expect(nextLesson(ux, (id) => true), isNull);
    });
  });
}
