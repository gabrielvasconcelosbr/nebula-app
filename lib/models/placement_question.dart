enum QuestionType {
  single,

  multiple,

  open,
}

class PlacementQuestion {
  final String trailId;

  final int block;

  final String prompt;
  final QuestionType type;

  final List<String> options;

  final int correctIndex;

  final List<int> correctIndexes;

  final List<String> acceptedAnswers;

  final bool isCode;

  final String? placeholder;

  const PlacementQuestion({
    required this.trailId,
    required this.block,
    required this.prompt,
    required this.options,
    required this.correctIndex,
  })  : type = QuestionType.single,
        correctIndexes = const [],
        acceptedAnswers = const [],
        isCode = false,
        placeholder = null;

  const PlacementQuestion.multiple({
    required this.trailId,
    required this.block,
    required this.prompt,
    required this.options,
    required this.correctIndexes,
  })  : type = QuestionType.multiple,
        correctIndex = -1,
        acceptedAnswers = const [],
        isCode = false,
        placeholder = null;

  const PlacementQuestion.open({
    required this.trailId,
    required this.block,
    required this.prompt,
    required this.acceptedAnswers,
    this.isCode = false,
    this.placeholder,
  })  : type = QuestionType.open,
        options = const [],
        correctIndex = -1,
        correctIndexes = const [];
}