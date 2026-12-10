import 'package:flutter/material.dart';
import '../theme/app_palette.dart';
import 'unit.dart';

class Subject {
  final String key; // folder name, e.g. web_technology
  final String name;
  final int colorIndex;
  final List<Unit> units;

  Subject({
    required this.key,
    required this.name,
    required this.colorIndex,
    List<Unit>? units,
  }) : units = units ?? [];

  PastelToken get token => AppPalette.tokenFor(colorIndex);
  Color get accent => token.accent;
  Color get pastelSurface => token.surface;
  Color get pastelDeep => token.deep;

  int get totalUnits => units.length;
  int get totalTopics => units.fold(0, (sum, u) => sum + u.totalTopics);
  int get doneTopics => units.fold(0, (sum, u) => sum + u.doneTopics);
  int get leftTopics => totalTopics - doneTopics;
  double get progress => totalTopics == 0 ? 0 : doneTopics / totalTopics;
  int get progressPercent => (progress * 100).round();
}
