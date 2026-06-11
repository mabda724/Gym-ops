import 'package:flutter/material.dart';

class FeatureModel {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;

  FeatureModel({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
}

class GoalModel {
  final String title;
  final int current;
  final int target;
  final String unit;
  final double progress;
  final String motivationalText;

  GoalModel({
    required this.title,
    required this.current,
    required this.target,
    required this.unit,
    required this.progress,
    required this.motivationalText,
  });
}

class RecommendedItem {
  final String title;
  final String subtitle;
  final String imagePath;
  final String duration;
  final String difficulty;
  final Color accentColor;

  RecommendedItem({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.duration,
    required this.difficulty,
    required this.accentColor,
  });
}

class MemberAvatar {
  final String name;
  final String? imageUrl;
  final Color? fallbackColor;

  MemberAvatar({
    required this.name,
    this.imageUrl,
    this.fallbackColor,
  });
}
