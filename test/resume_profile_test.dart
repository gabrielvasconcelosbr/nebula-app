import 'package:flutter101/models/resume_profile.dart';
import 'package:flutter101/services/resume_analysis_service.dart';
import 'package:flutter_test/flutter_test.dart';

ResumeProfile profileOf(List<String> names, {SkillCategory category = SkillCategory.tools}) {
  return ResumeProfile(
    skills: [for (final name in names) ResumeSkill(name: name, category: category)],
  );
}

void main() {
  group('destaques', () {
    test('o exemplo começa com 3 destaques e pode continuar', () {
      final profile = sampleResumeProfile();

      expect(profile.highlightedCount, 3);
      expect(profile.canContinue, isTrue);
    });

    test('destaca até 5 e ignora o sexto', () {
      var profile = sampleResumeProfile();

      for (final name in ['Dart', 'SQL']) {
        final skill = profile.skills.firstWhere((s) => s.name == name);
        profile = profile.toggleHighlight(skill);
      }

      expect(profile.highlightedCount, 5);
      expect(profile.canHighlightMore, isFalse);

      final extra = profile.skills.firstWhere((s) => s.name == 'Figma');
      final unchanged = profile.toggleHighlight(extra);

      expect(unchanged.highlightedCount, 5);
      expect(identical(unchanged, profile), isTrue);
    });

    test('retirar o destaque reduz a contagem', () {
      final profile = sampleResumeProfile();
      final java = profile.skills.firstWhere((s) => s.name == 'Java');
      final changed = profile.toggleHighlight(java);

      expect(changed.highlightedCount, 2);
      expect(changed.canContinue, isFalse);
    });

    test('com poucas habilidades o mínimo é a quantidade que existe', () {
      final profile = profileOf(['Git', 'Figma']);

      expect(profile.requiredHighlights, 2);
      expect(profile.canContinue, isFalse);

      final both = profile.withDefaultHighlights();

      expect(both.highlightedCount, 2);
      expect(both.canContinue, isTrue);
    });

    test('sem habilidades não dá para continuar', () {
      const profile = ResumeProfile(skills: []);

      expect(profile.canContinue, isFalse);
    });

    test('destaques padrão escolhem as de maior domínio', () {
      const profile = ResumeProfile(
        skills: [
          ResumeSkill(name: 'A', category: SkillCategory.tools, proficiency: 1),
          ResumeSkill(name: 'B', category: SkillCategory.tools, proficiency: 4),
          ResumeSkill(name: 'C', category: SkillCategory.tools, proficiency: 3),
          ResumeSkill(name: 'D', category: SkillCategory.tools, proficiency: 2),
          ResumeSkill(name: 'E', category: SkillCategory.tools, proficiency: 4),
        ],
      );

      final names = profile.withDefaultHighlights().highlighted.map((s) => s.name).toSet();

      expect(names, {'B', 'E', 'C'});
    });

    test('destaques padrão não mexem em quem já tem o suficiente', () {
      final profile = sampleResumeProfile();

      expect(identical(profile.withDefaultHighlights(), profile), isTrue);
    });
  });

  group('adicionar e remover', () {
    test('adiciona uma habilidade nova com domínio 2', () {
      final profile = sampleResumeProfile().addSkill('Git', SkillCategory.tools);
      final git = profile.skills.last;

      expect(profile.skills.length, 26);
      expect(git.name, 'Git');
      expect(git.proficiency, 2);
      expect(git.highlighted, isFalse);
    });

    test('apara espaços e junta os repetidos', () {
      final profile = ResumeProfile(skills: const []).addSkill('  Visual   Studio  Code ', SkillCategory.tools);

      expect(profile.skills.single.name, 'Visual Studio Code');
    });

    test('ignora nome vazio', () {
      final profile = sampleResumeProfile();

      expect(identical(profile.addSkill('   ', SkillCategory.tools), profile), isTrue);
    });

    test('ignora repetida, mesmo com outra caixa, acento ou categoria', () {
      final profile = sampleResumeProfile();

      expect(identical(profile.addSkill('JAVA', SkillCategory.tools), profile), isTrue);
      expect(identical(profile.addSkill('portugues', SkillCategory.languages), profile), isTrue);
      expect(profile.hasSkill('  ingles '), isTrue);
      expect(profile.hasSkill('Rust'), isFalse);
    });

    test('remove a habilidade e atualiza os destaques', () {
      final profile = sampleResumeProfile();
      final java = profile.skills.firstWhere((s) => s.name == 'Java');
      final changed = profile.removeSkill(java);

      expect(changed.skills.length, 24);
      expect(changed.hasSkill('Java'), isFalse);
      expect(changed.highlightedCount, 2);
    });
  });

  group('categorias', () {
    test('agrupa só as que têm habilidades, na ordem da lista', () {
      final grouped = sampleResumeProfile().byCategory;

      expect(grouped.keys.toList(), SkillCategory.values);
      expect(grouped[SkillCategory.languages]!.map((s) => s.name), ['Português', 'Inglês']);
    });

    test('esconde categorias vazias', () {
      final profile = profileOf(['Git'], category: SkillCategory.tools);

      expect(profile.byCategory.keys.toList(), [SkillCategory.tools]);
    });

    test('todo rótulo existe', () {
      for (final category in SkillCategory.values) {
        expect(category.label, isNotEmpty, reason: category.name);
      }
    });

    test('todo nível tem rótulo e descrição', () {
      for (final level in SkillLevel.values) {
        expect(level.label, isNotEmpty, reason: level.name);
        expect(level.description, isNotEmpty, reason: level.name);
      }
    });
  });

  group('JSON', () {
    test('vai e volta sem perder nada', () {
      final original = sampleResumeProfile().copyWith(level: SkillLevel.advanced);
      final copy = ResumeProfile.fromJson(original.toJson());

      expect(copy.level, SkillLevel.advanced);
      expect(copy.focusAreas, original.focusAreas);
      expect(copy.isGeneric, isFalse);
      expect(copy.skills.length, original.skills.length);

      for (int i = 0; i < copy.skills.length; i++) {
        expect(copy.skills[i].name, original.skills[i].name);
        expect(copy.skills[i].category, original.skills[i].category);
        expect(copy.skills[i].proficiency, original.skills[i].proficiency);
        expect(copy.skills[i].highlighted, original.skills[i].highlighted);
      }
    });

    test('categoria desconhecida vira técnico e domínio é limitado a 1 a 4', () {
      final skill = ResumeSkill.fromJson({
        'name': 'X',
        'category': 'inexistente',
        'proficiency': 99,
      });

      expect(skill.category, SkillCategory.technical);
      expect(skill.proficiency, 4);
      expect(ResumeSkill.fromJson({'name': 'Y', 'proficiency': -3}).proficiency, 1);
    });

    test('campos opcionais ausentes ganham valores padrão', () {
      final profile = ResumeProfile.fromJson({'skills': <dynamic>[]});

      expect(profile.level, SkillLevel.beginner);
      expect(profile.focusAreas, isEmpty);
      expect(profile.isGeneric, isFalse);
    });
  });

  group('nível de cada habilidade', () {
    ResumeSkill find(ResumeProfile profile, String name) {
      return profile.skills.firstWhere((skill) => skill.name == name);
    }

    test('ajusta o nível de uma habilidade e mantém as outras', () {
      final profile = sampleResumeProfile();
      final changed = profile.setProficiency(find(profile, 'Inglês'), 4);

      expect(find(changed, 'Inglês').proficiency, 4);
      expect(find(changed, 'Português').proficiency, find(profile, 'Português').proficiency);
      expect(changed.skills.length, profile.skills.length);
    });

    test('o mesmo nível devolve o mesmo perfil', () {
      final profile = sampleResumeProfile();
      final english = find(profile, 'Inglês');

      expect(identical(profile.setProficiency(english, english.proficiency), profile), isTrue);
    });

    test('o nível fica sempre entre 1 e 4', () {
      final profile = sampleResumeProfile();
      final english = find(profile, 'Inglês');

      expect(find(profile.setProficiency(english, 9), 'Inglês').proficiency, 4);
      expect(find(profile.setProficiency(english, 0), 'Inglês').proficiency, 1);
      expect(find(profile.setProficiency(english, -5), 'Inglês').proficiency, 1);
    });

    test('habilidade que não existe não muda nada', () {
      final profile = sampleResumeProfile();
      const stranger = ResumeSkill(name: 'Rust', category: SkillCategory.programming);

      expect(identical(profile.setProficiency(stranger, 4), profile), isTrue);
    });

    test('ajustar o nível não mexe no destaque', () {
      final profile = sampleResumeProfile();
      final java = find(profile, 'Java');
      final changed = profile.setProficiency(java, 1);

      expect(find(changed, 'Java').highlighted, isTrue);
      expect(changed.highlightedCount, profile.highlightedCount);
      expect(changed.canContinue, isTrue);
    });

    test('o nível ajustado sobrevive ao JSON', () {
      final profile = sampleResumeProfile();
      final changed = profile.setProficiency(find(profile, 'SQL'), 1);
      final copy = ResumeProfile.fromJson(changed.toJson());

      expect(find(copy, 'SQL').proficiency, 1);
    });

    test('os nomes dos quatro níveis', () {
      expect(proficiencyLabels, ['Noções', 'Básico', 'Médio', 'Avançado']);
      expect(proficiencyLabel(1), 'Noções');
      expect(proficiencyLabel(3), 'Médio');
      expect(proficiencyLabel(4), 'Avançado');
    });

    test('nível fora do intervalo usa o nome mais próximo', () {
      expect(proficiencyLabel(0), 'Noções');
      expect(proficiencyLabel(7), 'Avançado');
    });

    test('há um nome para cada nível possível', () {
      expect(proficiencyLabels.length, ResumeSkill.maxProficiency);
    });
  });

  group('perfil geral', () {
    test('não tem habilidades e se marca como geral', () {
      const profile = ResumeProfile.generic();

      expect(profile.isGeneric, isTrue);
      expect(profile.skills, isEmpty);
      expect(profile.level, SkillLevel.beginner);
      expect(profile.canContinue, isFalse);
    });

    test('o marcador de geral sobrevive ao JSON', () {
      final copy = ResumeProfile.fromJson(const ResumeProfile.generic().toJson());

      expect(copy.isGeneric, isTrue);
    });
  });
}
