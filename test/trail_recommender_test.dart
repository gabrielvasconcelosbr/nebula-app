import 'package:flutter101/data/trails_data.dart';
import 'package:flutter101/models/resume_profile.dart';
import 'package:flutter101/services/trail_recommender.dart';
import 'package:flutter_test/flutter_test.dart';

ResumeProfile profileOf(List<String> names, {List<String> highlighted = const []}) {
  return ResumeProfile(
    skills: [
      for (final name in names)
        ResumeSkill(
          name: name,
          category: SkillCategory.tools,
          highlighted: highlighted.contains(name),
        ),
    ],
  );
}

List<String> order(ResumeProfile profile) {
  return recommendTrails(profile, trails).map((match) => match.trail.id).toList();
}

void main() {
  final catalogOrder = trails.map((trail) => trail.id).toList();

  group('recommendTrails', () {
    test('Flutter e Dart levam para mobile', () {
      final matches = recommendTrails(profileOf(['Flutter', 'Dart']), trails);

      expect(matches.first.trail.id, 'mobile');
      expect(matches.first.score, 2);
      expect(matches.first.matchedSkills, ['Flutter', 'Dart']);
    });

    test('Figma e experiência do usuário levam para UX', () {
      expect(order(profileOf(['Figma', 'Experiência do usuário'])).first, 'ux');
    });

    test('Java, SQL, API e Spring levam para API', () {
      expect(order(profileOf(['Java', 'SQL', 'API', 'Spring'])).first, 'api');
    });

    test('Unity e C# levam para jogos', () {
      expect(order(profileOf(['Unity', 'C#'])).first, 'game');
    });

    test('JavaScript sozinho não conta como Java', () {
      final matches = recommendTrails(profileOf(['JavaScript']), trails);

      expect(matches.every((match) => match.score == 0), isTrue);
    });

    test('a palavra quiz não conta como UI', () {
      final matches = recommendTrails(profileOf(['Quiz']), trails);

      expect(matches.every((match) => match.score == 0), isTrue);
    });

    test('prefixos funcionam: prototipagem e microsserviços', () {
      expect(order(profileOf(['Prototipagem'])).first, 'ux');
      expect(order(profileOf(['Microsserviços'])).first, 'api');
    });

    test('habilidade destacada vale o dobro', () {
      final profile = profileOf(['Figma', 'Dart'], highlighted: ['Dart']);
      final matches = recommendTrails(profile, trails);

      expect(matches.first.trail.id, 'mobile');
      expect(matches.first.score, 2);
      expect(matches.firstWhere((m) => m.trail.id == 'ux').score, 1);
    });

    test('empate segue a ordem do catálogo', () {
      expect(order(profileOf(['Figma', 'Dart'])), ['ux', 'mobile', 'game', 'api']);
    });

    test('perfil vazio e perfil geral seguem a ordem do catálogo', () {
      expect(order(const ResumeProfile(skills: [])), catalogOrder);
      expect(order(const ResumeProfile.generic()), catalogOrder);
    });

    test('devolve uma recomendação para cada trilha do catálogo', () {
      final matches = recommendTrails(profileOf(['Flutter']), trails);

      expect(matches.length, trails.length);
      expect(matches.map((m) => m.trail.id).toSet(), catalogOrder.toSet());
    });

    test('o exemplo do app aponta uma trilha com pontuação', () {
      final profile = ResumeProfile(
        skills: [
          const ResumeSkill(name: 'Java', category: SkillCategory.programming, highlighted: true),
          const ResumeSkill(name: 'SQL', category: SkillCategory.programming),
          const ResumeSkill(name: 'Dart', category: SkillCategory.programming),
        ],
      );

      expect(recommendTrails(profile, trails).first.score, greaterThan(0));
    });
  });

  group('focusAreasFor', () {
    test('usa as áreas que a análise trouxe, no máximo 3', () {
      final profile = const ResumeProfile(
        skills: [],
        focusAreas: ['a', 'b', 'c', 'd'],
      );

      expect(focusAreasFor(profile, recommendTrails(profile, trails)), ['a', 'b', 'c']);
    });

    test('sem áreas da análise, usa as das 3 trilhas mais indicadas', () {
      final profile = profileOf(['Flutter', 'Dart']);
      final areas = focusAreasFor(profile, recommendTrails(profile, trails));

      expect(areas.length, 3);
      expect(areas.first, 'desenvolvimento de apps mobile');
    });
  });

  group('focusLines', () {
    test('lista vazia não gera linhas', () {
      expect(focusLines([]), isEmpty);
    });

    test('um item termina com ponto', () {
      expect(focusLines(['a']), ['a.']);
    });

    test('dois itens usam "e" e ponto', () {
      expect(focusLines(['a', 'b']), ['a e', 'b.']);
    });

    test('três itens usam vírgula, "e" e ponto', () {
      expect(focusLines(['a', 'b', 'c']), ['a,', 'b e', 'c.']);
    });

    test('quatro itens mantêm o padrão', () {
      expect(focusLines(['a', 'b', 'c', 'd']), ['a,', 'b,', 'c e', 'd.']);
    });
  });

  group('durationMinutes', () {
    test('lê horas, minutos e os dois juntos', () {
      expect(durationMinutes('5h'), 300);
      expect(durationMinutes('2 h'), 120);
      expect(durationMinutes('35min'), 35);
      expect(durationMinutes('4h 20min'), 260);
    });

    test('texto sem tempo devolve nulo', () {
      expect(durationMinutes(''), isNull);
      expect(durationMinutes('em breve'), isNull);
    });
  });
}
