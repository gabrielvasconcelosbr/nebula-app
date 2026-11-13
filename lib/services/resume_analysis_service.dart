import '../models/picked_resume.dart';
import '../models/resume_profile.dart';

class AnalysisUpdate {
  final int stepIndex;
  final double progress;
  final ResumeProfile? result;

  const AnalysisUpdate({
    required this.stepIndex,
    required this.progress,
    this.result,
  });

  bool get isDone => result != null;
}

abstract class ResumeAnalysisService {
  static ResumeAnalysisService instance = const MockResumeAnalysisService();

  Stream<AnalysisUpdate> analyze(PickedResume file);
}

class MockResumeAnalysisService implements ResumeAnalysisService {
  final Duration tick;
  final int ticks;
  final Object? error;

  const MockResumeAnalysisService({
    this.tick = const Duration(milliseconds: 120),
    this.ticks = 50,
    this.error,
  });

  static int stepFor(double progress) {
    if (progress < 0.25) return 0;
    if (progress < 0.8) return 1;
    return 2;
  }

  @override
  Stream<AnalysisUpdate> analyze(PickedResume file) async* {
    for (var i = 0; i <= ticks; i++) {
      if (tick > Duration.zero) await Future<void>.delayed(tick);

      if (error != null && i == ticks ~/ 2) throw error!;

      if (i == ticks) {
        yield AnalysisUpdate(
          stepIndex: 2,
          progress: 1,
          result: sampleResumeProfile(),
        );
        return;
      }

      final progress = i / ticks;

      yield AnalysisUpdate(stepIndex: stepFor(progress), progress: progress);
    }
  }
}

ResumeProfile sampleResumeProfile() {
  const skills = [
    ResumeSkill(name: 'Português', category: SkillCategory.languages, proficiency: 4),
    ResumeSkill(name: 'Inglês', category: SkillCategory.languages, proficiency: 3),
    ResumeSkill(name: 'OOP', category: SkillCategory.technical, proficiency: 3),
    ResumeSkill(name: 'Script do cliente', category: SkillCategory.technical, proficiency: 4),
    ResumeSkill(
      name: 'Experiência do usuário',
      category: SkillCategory.functional,
      proficiency: 3,
      highlighted: true,
    ),
    ResumeSkill(name: 'Gherkin', category: SkillCategory.programming, proficiency: 4),
    ResumeSkill(
      name: 'Java',
      category: SkillCategory.programming,
      proficiency: 3,
      highlighted: true,
    ),
    ResumeSkill(
      name: 'JavaScript',
      category: SkillCategory.programming,
      proficiency: 4,
      highlighted: true,
    ),
    ResumeSkill(name: 'SQL', category: SkillCategory.programming, proficiency: 3),
    ResumeSkill(name: 'Dart', category: SkillCategory.programming, proficiency: 3),
    ResumeSkill(name: 'JUnit', category: SkillCategory.frameworks, proficiency: 2),
    ResumeSkill(name: 'Spring', category: SkillCategory.frameworks, proficiency: 3),
    ResumeSkill(name: 'Angular', category: SkillCategory.frameworks, proficiency: 2),
    ResumeSkill(name: 'Microsoft Office', category: SkillCategory.enterpriseSoftware, proficiency: 3),
    ResumeSkill(name: 'Microsoft Word', category: SkillCategory.enterpriseSoftware, proficiency: 3),
    ResumeSkill(name: 'Microsoft Excel', category: SkillCategory.enterpriseSoftware, proficiency: 3),
    ResumeSkill(name: 'ServiceNow', category: SkillCategory.tools, proficiency: 3),
    ResumeSkill(name: 'API', category: SkillCategory.tools, proficiency: 1),
    ResumeSkill(name: 'Cypress', category: SkillCategory.tools, proficiency: 3),
    ResumeSkill(name: 'Selenium', category: SkillCategory.tools, proficiency: 3),
    ResumeSkill(name: 'Figma', category: SkillCategory.tools, proficiency: 2),
    ResumeSkill(name: 'Scrum', category: SkillCategory.methods, proficiency: 3),
    ResumeSkill(name: 'MVC', category: SkillCategory.methods, proficiency: 3),
    ResumeSkill(name: 'SOLID', category: SkillCategory.methods, proficiency: 2),
    ResumeSkill(name: 'Metodologia Ágil', category: SkillCategory.domains, proficiency: 3),
  ];

  return const ResumeProfile(
    skills: skills,
    level: SkillLevel.intermediate,
    focusAreas: [
      'desenvolvimento de interfaces com Flutter',
      'versionamento com Git',
      'integração com APIs REST',
    ],
  );
}
