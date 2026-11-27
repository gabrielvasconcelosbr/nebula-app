import 'package:flutter101/models/resume_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const profile = ResumeProfile(
    skills: [
      ResumeSkill(name: 'Figma', category: SkillCategory.tools, proficiency: 3),
    ],
    lessonLinks: [
      LessonLink(lesson: 'Wireframes e protótipos', skills: ['Figma', 'Prototipagem']),
    ],
  );

  test('salva e carrega as ligações', () {
    final loaded = ResumeProfile.fromJson(profile.toJson());

    expect(loaded.lessonLinks.length, 1);
    expect(loaded.lessonLinks.first.lesson, 'Wireframes e protótipos');
    expect(loaded.lessonLinks.first.skills, ['Figma', 'Prototipagem']);
  });

  test('perfil salvo antes das ligações carrega com a lista vazia', () {
    final loaded = ResumeProfile.fromJson({
      'skills': [],
      'level': 'beginner',
      'focusAreas': [],
    });

    expect(loaded.lessonLinks, isEmpty);
  });

  test('editar uma habilidade mantém as ligações', () {
    final edited = profile.setProficiency(profile.skills.first, 4);

    expect(edited.lessonLinks.length, 1);
  });

  test('ignora ligações sem aula ou com dados estranhos', () {
    final loaded = ResumeProfile.fromJson({
      'skills': [],
      'lessonLinks': [
        {'lesson': '', 'skills': ['Figma']},
        {'lesson': 'Personas e Proto-Personas', 'skills': ['Pesquisa', 42]},
        'texto solto',
      ],
    });

    expect(loaded.lessonLinks.length, 1);
    expect(loaded.lessonLinks.first.skills, ['Pesquisa']);
  });
}