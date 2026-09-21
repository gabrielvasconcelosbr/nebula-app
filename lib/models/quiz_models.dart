enum ContentTrack { frontend, backend, uxui, softSkills, gestao }

class QuizOption {
  final String label;
  final Map<ContentTrack, int> weights;

  const QuizOption({this.weights = const {}, required this.label});
}

class QuizQuestion {
  final String question;
  final String imagePath;
  final List<QuizOption> options;
  final bool isMoodQuestion;
  final double imageScale;

  const QuizQuestion({
    required this.question,
    required this.imagePath,
    required this.options,
    this.isMoodQuestion = false,
    this.imageScale = 1.0,
  });
}

class QuizScoreTracker {
  final Map<ContentTrack, int> _scores = {
    for (var track in ContentTrack.values) track: 0,
  };

  String? mood;

  void addOption(QuizQuestion question, QuizOption option) {
    if (question.isMoodQuestion) {
      mood = option.label;
      return;
    }

    option.weights.forEach((track, weight) {
      _scores[track] = (_scores[track] ?? 0) + weight;
    });
  }

  ContentTrack get dominantTrack {
    return _scores.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  Map<ContentTrack, int> get scores => Map.unmodifiable(_scores);

  Map<String, dynamic> toJson() => {
        'dominantTrack': dominantTrack.name,
        'mood': mood,
        'scores': scores.map((track, value) => MapEntry(track.name, value)),
      };
}