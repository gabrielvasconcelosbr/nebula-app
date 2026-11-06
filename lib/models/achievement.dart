class Achievement {
  final String id;
  final String title;
  final String description;
  final String imagePath;
  final double imageScale;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    this.imageScale = 1.0,
  });
}