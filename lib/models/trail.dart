import 'package:flutter/material.dart';

class Lesson {
  final String id;
  final String title;
  final String? videoId;
  final int? seconds;
  final String? author;

  const Lesson({
    required this.id,
    required this.title,
    this.videoId,
    this.seconds,
    this.author,
  });

  bool get hasVideo => videoId != null && videoId!.isNotEmpty;

  String? get videoUrl => hasVideo ? 'https://www.youtube.com/watch?v=$videoId' : null;
}

String formatLessonDuration(int seconds) {
  final total = seconds < 0 ? 0 : seconds;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final rest = (total % 60).toString().padLeft(2, '0');

  if (hours > 0) return '$hours:${minutes.toString().padLeft(2, '0')}:$rest';

  return '$minutes:$rest';
}

class Trail {
  final String id;
  final String title;
  final String? listTitleOverride;
  final String subtitle;
  final String description;
  final String instructor;
  final String instructorAsset;
  final String duration;
  final String imageAsset;
  final double iconFractionW;
  final double iconFractionH;
  final Color color;
  final Color iconColor;
  final IconData icon;
  final List<String> tags;
  final List<Lesson> lessons;
  final String? playlistUrl;

  const Trail({
    required this.id,
    required this.title,
    this.listTitleOverride,
    required this.subtitle,
    required this.description,
    required this.instructor,
    required this.instructorAsset,
    required this.duration,
    required this.imageAsset,
    this.iconFractionW = 0.5,
    this.iconFractionH = 0.5,
    required this.color,
    required this.iconColor,
    required this.icon,
    required this.tags,
    required this.lessons,
    this.playlistUrl,
  });

  String get listTitle => listTitleOverride ?? title;
}
