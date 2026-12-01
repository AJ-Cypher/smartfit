import 'package:flutter/material.dart';

const _defaultIcon = Icons.bolt;

const _iconsByKeyword = <String, IconData>{
  'pecho': Icons.fitness_center,
  'espalda': Icons.accessibility_new,
  'trapecio': Icons.accessibility_new,
  'lumbar': Icons.accessibility_new,
  'hombro': Icons.sports_gymnastics,
  'cuello': Icons.sports_gymnastics,
  'biceps': Icons.sports_martial_arts,
  'triceps': Icons.sports_martial_arts,
  'antebrazo': Icons.sports_martial_arts,
  'abdomen': Icons.self_improvement,
  'oblicuo': Icons.self_improvement,
  'gluteo': Icons.directions_run,
  'cuadriceps': Icons.directions_run,
  'isquio': Icons.directions_run,
  'aductor': Icons.directions_run,
  'abductor': Icons.directions_run,
  'pantorrilla': Icons.directions_run,
};

/// Icono que representa a un grupo muscular.
IconData iconForMuscleGroup(String muscleGroup) {
  final name = muscleGroup.toLowerCase();
  for (final entry in _iconsByKeyword.entries) {
    if (name.contains(entry.key)) return entry.value;
  }
  return _defaultIcon;
}