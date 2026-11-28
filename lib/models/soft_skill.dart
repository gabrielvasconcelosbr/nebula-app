import 'package:flutter/material.dart';

String formatSoftSkillDuration(int totalSeconds) {
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');

  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$seconds';
  }

  return '$minutes:$seconds';
}

class SoftSkillModule {
  final String id;
  final String title;
  final int seconds;
  final String? videoId;
  final String? videoTitle;
  final String? author;

  const SoftSkillModule({
    required this.id,
    required this.title,
    required this.seconds,
    this.videoId,
    this.videoTitle,
    this.author,
  });

  bool get hasVideo => videoId != null && videoId!.isNotEmpty;

  String? get videoUrl => hasVideo ? 'https://www.youtube.com/watch?v=$videoId' : null;

  String get durationLabel => formatSoftSkillDuration(seconds);
}

class SoftSkill {
  final String id;
  final String title;
  final String description;
  final String cardAsset;
  final String? thumbnailAsset;
  final IconData icon;
  final bool featured;
  final List<SoftSkillModule> modules;

  const SoftSkill({
    required this.id,
    required this.title,
    required this.description,
    required this.cardAsset,
    this.thumbnailAsset,
    required this.icon,
    this.featured = false,
    required this.modules,
  });

  int get totalSeconds => modules.fold(0, (sum, module) => sum + module.seconds);

  String get durationLabel => formatSoftSkillDuration(totalSeconds);
}
