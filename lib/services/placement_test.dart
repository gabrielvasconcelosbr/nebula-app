import '../data/placement_questions_data.dart';
import '../models/placement_question.dart';
import '../models/resume_profile.dart';
import '../models/trail.dart';

/// Teste de nivelamento de um curso.
class PlacementTest {
  const PlacementTest();

  /// Acertos necessários, em cada terço, para pular aquele terço.
  static const int minCorrectPerBlock = 2;

  /// As perguntas do curso, na ordem: primeiro o 1º terço, depois o 2º.
  List<PlacementQuestion> questionsFor(Trail trail) {
    return placementQuestions
        .where((question) => question.trailId == trail.id)
        .toList()
      ..sort((a, b) => a.block.compareTo(b.block));
  }

  /// [answers]: para cada pergunta, a posição da opção escolhida.
  /// null (ou pergunta sem resposta) significa "Não sei" e conta como erro.
  SkillLevel levelFrom(
    List<PlacementQuestion> questions,
    Map<PlacementQuestion, int?> answers,
  ) {
    var level = SkillLevel.beginner;

    for (final block in [1, 2]) {
      final inBlock = questions.where((question) => question.block == block);
      final correct = inBlock
          .where((question) => answers[question] == question.correctIndex)
          .length;

      // Os terços são em ordem: quem não passa num, para por aí.
      if (inBlock.isEmpty || correct < minCorrectPerBlock) break;

      level = block == 1 ? SkillLevel.intermediate : SkillLevel.advanced;
    }

    return level;
  }
}