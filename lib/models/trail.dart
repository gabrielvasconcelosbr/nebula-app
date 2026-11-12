import 'package:flutter/material.dart';

class Lesson {
  final String id;
  final String title;

  const Lesson({required this.id, required this.title});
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
  });

  String get listTitle => listTitleOverride ?? title;
}