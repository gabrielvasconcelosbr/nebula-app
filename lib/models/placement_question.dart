class PlacementQuestion {
  final String trailId;

  final int block;

  final String prompt;
  final List<String> options;

  final int correctIndex;

  const PlacementQuestion({
    required this.trailId,
    required this.block,
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });
}