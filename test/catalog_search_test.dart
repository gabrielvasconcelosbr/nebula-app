import 'package:flutter101/services/catalog_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalize e tokens', () {
    test('tira acentos e deixa em minúsculas', () {
      expect(CatalogSearch.normalize('Ação Já'), 'acao ja');
    });

    test('separa a consulta em palavras', () {
      expect(CatalogSearch.tokens('UX/UI Design'), ['ux', 'ui', 'design']);
      expect(CatalogSearch.tokens('C++'), ['c++']);
    });

    test('só busca com pelo menos 2 caracteres', () {
      expect(CatalogSearch.isSearchable(''), isFalse);
      expect(CatalogSearch.isSearchable('  '), isFalse);
      expect(CatalogSearch.isSearchable('a'), isFalse);
      expect(CatalogSearch.isSearchable('ux'), isTrue);
    });
  });

  group('busca de trilhas', () {
    test('UX/UI Design encontra a trilha de UX', () {
      final ids = CatalogSearch.searchTrails('UX/UI Design').map((t) => t.id);

      expect(ids, ['ux']);
    });

    test('Figma encontra a trilha de UX', () {
      expect(CatalogSearch.searchTrails('Figma').map((t) => t.id), ['ux']);
    });

    test('Java e C++ encontram trilhas pelas etiquetas', () {
      expect(CatalogSearch.searchTrails('Java').map((t) => t.id), ['api']);
      expect(CatalogSearch.searchTrails('C++').map((t) => t.id), ['game']);
    });

    test('categoria sem curso volta vazia', () {
      expect(CatalogSearch.searchTrails('Motion Design'), isEmpty);
      expect(CatalogSearch.searchLessons('Motion Design'), isEmpty);
    });

    test('consulta curta ou vazia não devolve nada', () {
      expect(CatalogSearch.searchTrails(''), isEmpty);
      expect(CatalogSearch.searchTrails('u'), isEmpty);
    });
  });

  group('busca de aulas', () {
    test('ignora acentos e maiúsculas', () {
      final ids = CatalogSearch.searchLessons('INTRODUCAO').map((h) => h.lesson.id);

      expect(ids, ['mobile-1']);
    });

    test('cada resultado traz a trilha da aula', () {
      final hits = CatalogSearch.searchLessons('api');

      expect(hits, isNotEmpty);
      expect(hits.every((hit) => hit.lesson.id.startsWith('${hit.trail.id}-')), isTrue);
    });
  });
}