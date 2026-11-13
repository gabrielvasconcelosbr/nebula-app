import '../services/resume_rules.dart';

class PickedResume {
  final String name;
  final int sizeBytes;
  final String? path;

  const PickedResume({
    required this.name,
    required this.sizeBytes,
    this.path,
  });

  String get extension => fileExtension(name);

  String get typeLabel => extension.toUpperCase();
}
