import 'dart:math';
import '../utils/stable_seed.dart';

enum ExerciseType { multipleChoice, trueFalse, fillBlank, ordering }

class Exercise {
  final String id;
  final String trailId;
  final String lessonId;
  final ExerciseType type;
  final String prompt;
  final List<String> options;
  final int answer;
  final String explanation;

  const Exercise({
    required this.id,
    required this.trailId,
    required this.lessonId,
    required this.type,
    required this.prompt,
    required this.options,
    this.answer = 0,
    required this.explanation,
  });

  String get typeLabel {
    switch (type) {
      case ExerciseType.multipleChoice:
        return 'Múltipla escolha';
      case ExerciseType.trueFalse:
        return 'Verdadeiro ou falso';
      case ExerciseType.fillBlank:
        return 'Completar a lacuna';
      case ExerciseType.ordering:
        return 'Ordenar etapas';
    }
  }

  List<int> presentationOrder() {
    final indexes = List<int>.generate(options.length, (i) => i);

    if (type != ExerciseType.ordering || indexes.length < 2) return indexes;

    indexes.shuffle(Random(stableSeed(id)));

    final isSorted = List.generate(indexes.length, (i) => indexes[i] == i)
        .every((same) => same);

    if (isSorted) indexes.add(indexes.removeAt(0));

    return indexes;
  }
}
