enum ContentTrack { frontend, backend, uxui, softSkills, gestao }

extension ContentTrackLabel on ContentTrack {
  String get title {
    switch (this) {
      case ContentTrack.frontend:
        return 'Front-End';
      case ContentTrack.backend:
        return 'Back-End';
      case ContentTrack.uxui:
        return 'UX/UI Design';
      case ContentTrack.softSkills:
        return 'Soft Skills';
      case ContentTrack.gestao:
        return 'Gestão e Inovação';
    }
  }
}

class QuizOption {
  final String label;
  final Map<ContentTrack, int> weights;
  final int? minutes;

  const QuizOption({
    required this.label,
    this.weights = const {},
    this.minutes,
  });
}

class QuizQuestion {
  final String question;
  final String imagePath;
  final List<QuizOption> options;
  final bool isMoodQuestion;
  final bool isTimeQuestion;
  final double imageScale;

  const QuizQuestion({
    required this.question,
    required this.imagePath,
    required this.options,
    this.isMoodQuestion = false,
    this.isTimeQuestion = false,
    this.imageScale = 1.0,
  });
}

class QuizScoreTracker {
  final Map<ContentTrack, int> _scores = {
    for (var track in ContentTrack.values) track: 0,
  };

  String? mood;
  int? dailyMinutes;

  void addOption(QuizQuestion question, QuizOption option) {
    if (question.isMoodQuestion) {
      mood = option.label;
      return;
    }

    if (question.isTimeQuestion) {
      dailyMinutes = option.minutes;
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
        'dailyMinutes': dailyMinutes,
        'scores': scores.map((track, value) => MapEntry(track.name, value)),
      };
}

class QuizResult {
  final ContentTrack dominantTrack;
  final String? mood;
  final int? dailyMinutes;
  final Map<ContentTrack, int> scores;

  const QuizResult({
    required this.dominantTrack,
    required this.mood,
    required this.scores,
    this.dailyMinutes,
  });

  factory QuizResult.fromTracker(QuizScoreTracker tracker) {
    return QuizResult(
      dominantTrack: tracker.dominantTrack,
      mood: tracker.mood,
      dailyMinutes: tracker.dailyMinutes,
      scores: tracker.scores,
    );
  }

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    final rawScores = json['scores'] as Map<String, dynamic>;

    return QuizResult(
      dominantTrack: ContentTrack.values.byName(json['dominantTrack'] as String),
      mood: json['mood'] as String?,
      dailyMinutes: json['dailyMinutes'] as int?,
      scores: rawScores.map(
        (key, value) => MapEntry(ContentTrack.values.byName(key), value as int),
      ),
    );
  }

  String? get dailyTimeLabel {
    final minutes = dailyMinutes;
    if (minutes == null) return null;
    if (minutes < 60) return '${minutes}min';

    final hours = minutes ~/ 60;
    return minutes >= 120 ? '${hours}h+' : '${hours}h';
  }

  Map<String, dynamic> toJson() => {
        'dominantTrack': dominantTrack.name,
        'mood': mood,
        'dailyMinutes': dailyMinutes,
        'scores': scores.map((track, value) => MapEntry(track.name, value)),
      };
}