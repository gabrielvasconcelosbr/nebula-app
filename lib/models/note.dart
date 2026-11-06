String _two(int value) => value.toString().padLeft(2, '0');

class Note {
  final String id;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Note({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
  });

  String get title {
    final firstLine = text.trim().split('\n').first.trim();
    return firstLine.isEmpty ? 'Sem título' : firstLine;
  }

  String get preview {
    final lines = text.trim().split('\n');
    if (lines.length < 2) return '';
    return lines.skip(1).join(' ').trim();
  }

  String get updatedLabel {
    return '${_two(updatedAt.day)}/${_two(updatedAt.month)} · '
        '${_two(updatedAt.hour)}:${_two(updatedAt.minute)}';
  }

  Note copyWith({String? text, DateTime? updatedAt}) {
    return Note(
      id: id,
      text: text ?? this.text,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}