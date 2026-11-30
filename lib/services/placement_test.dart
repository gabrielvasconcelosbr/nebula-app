import '../data/placement_questions_data.dart';
import '../models/placement_question.dart';
import '../models/resume_profile.dart';
import '../models/trail.dart';
import 'catalog_search.dart';

/// Teste de nivelamento de um curso.
class PlacementTest {
  const PlacementTest();

  /// Quantos erros são tolerados em cada terço para ainda pular aquele terço.
  static const int allowedMistakesPerBlock = 1;

  /// As perguntas do curso, na ordem: primeiro o 1º terço, depois o 2º.
  List<PlacementQuestion> questionsFor(Trail trail) {
    return placementQuestions
        .where((question) => question.trailId == trail.id)
        .toList()
      ..sort((a, b) => a.block.compareTo(b.block));
  }

  /// Corrige uma resposta. O formato de [answer] depende do tipo:
  /// - escolha única: a posição da opção (int);
  /// - múltipla escolha: as posições marcadas (um conjunto de int);
  /// - resposta aberta: o texto digitado (String).
  /// null significa "Não sei" e conta como erro.
  bool isCorrect(PlacementQuestion question, Object? answer) {
    switch (question.type) {
      case QuestionType.single:
        return answer is int && answer == question.correctIndex;

      case QuestionType.multiple:
        if (answer is! Iterable<int>) return false;
        final chosen = answer.toSet();
        final expected = question.correctIndexes.toSet();
        return chosen.length == expected.length && chosen.containsAll(expected);

      case QuestionType.open:
        if (answer is! String) return false;
        final typed = _normalize(answer, isCode: question.isCode);
        if (typed.isEmpty) return false;
        return question.acceptedAnswers
            .any((accepted) => _normalize(accepted, isCode: question.isCode) == typed);
    }
  }

  /// [answers]: para cada pergunta, a resposta dada (veja [isCorrect]).
  SkillLevel levelFrom(
    List<PlacementQuestion> questions,
    Map<PlacementQuestion, Object?> answers,
  ) {
    var level = SkillLevel.beginner;

    for (final block in [1, 2]) {
      final inBlock = questions.where((question) => question.block == block).toList();
      final correct = inBlock
          .where((question) => isCorrect(question, answers[question]))
          .length;
      final required = inBlock.length - allowedMistakesPerBlock;

      // Os terços são em ordem: quem não passa num, para por aí.
      if (inBlock.isEmpty || correct < required) break;

      level = block == 1 ? SkillLevel.intermediate : SkillLevel.advanced;
    }

    return level;
  }

  /// Deixa a resposta num formato comparável: minúsculas, sem acentos,
  /// sem espaços sobrando e sem ponto ou ponto e vírgula no final.
  /// Em código, todos os espaços são ignorados.
  String _normalize(String text, {required bool isCode}) {
    var result = CatalogSearch.normalize(text.trim());
    result = result.replaceAll(RegExp(r'[.;]+$'), '');
    result = isCode
        ? result.replaceAll(RegExp(r'\s+'), '')
        : result.replaceAll(RegExp(r'\s+'), ' ');
    return result.trim();
  }
}