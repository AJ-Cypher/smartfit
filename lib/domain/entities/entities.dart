class RoutineExercise {
  const RoutineExercise({
    required this.id,
    required this.dayId,
    required this.exerciseId,
    required this.name,
    required this.muscleGroup,
    required this.sets,
    required this.repsMin,
    required this.repsMax,
    required this.targetWeightLbs,
    required this.notes,
  });

  final int id, dayId, exerciseId, sets, repsMin, repsMax;
  final String name, muscleGroup, notes;
  final double targetWeightLbs;

  String get repsLabel => repsMin == repsMax ? '$repsMin' : '$repsMin-$repsMax';
}

class RoutineDay {
  RoutineDay withExercises(List<RoutineExercise> newExercises) =>
      RoutineDay(id: id, name: name, weekday: weekday, exercises: newExercises);
  String get dominantMuscleGroup {
    final setsByGroup = <String, int>{};
    for (final exercise in exercises) {
      if (exercise.muscleGroup.isEmpty) continue;
      setsByGroup[exercise.muscleGroup] =
          (setsByGroup[exercise.muscleGroup] ?? 0) + exercise.sets;
    }
    if (setsByGroup.isEmpty) return '';
    return setsByGroup.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  const RoutineDay({
    required this.id,
    required this.name,
    required this.weekday,
    required this.exercises,
  });

  final int id;
  final String name;
  final int weekday; // 1 = lunes ... 7 = domingo
  final List<RoutineExercise> exercises;
}

class LoggedSet {
  const LoggedSet({
    required this.exerciseId,
    required this.setNumber,
    required this.reps,
    required this.weightLbs,
  });

  final int exerciseId, setNumber, reps;
  final double weightLbs;

  String get key => '$exerciseId-$setNumber';
}

/// Series de un ejercicio en un día concreto de la semana (1 = lunes ... 7 = domingo).
class DaySets {
  const DaySets({required this.weekday, required this.sets});
  final int weekday, sets;
}

/// Un ejercicio dentro del recuento semanal, con las series que hace cada día.
class ExerciseVolume {
  const ExerciseVolume({required this.name, required this.days});
  final String name;
  final List<DaySets> days;

  int get sets => days.fold(0, (a, d) => a + d.sets);
}

/// Recuento semanal de un grupo muscular, desglosado por ejercicio.
class MuscleVolume {
  const MuscleVolume({required this.muscleGroup, required this.exercises});
  final String muscleGroup;
  final List<ExerciseVolume> exercises;

  int get weeklySets => exercises.fold(0, (a, e) => a + e.sets);
  int get daysPerWeek => {
    for (final e in exercises)
      for (final d in e.days) d.weekday,
  }.length;
}

/// Datos que el usuario escribe al crear o editar un ejercicio de la rutina.
class ExerciseInput {
  const ExerciseInput({
    required this.name,
    required this.muscleGroup,
    required this.sets,
    required this.repsMin,
    required this.repsMax,
    required this.weightLbs,
    required this.notes,
  });

  final String name, muscleGroup, notes;
  final int sets, repsMin, repsMax;
  final double weightLbs;

  /// Reglas de negocio: series >= 1, reps mín <= reps máx, peso >= 0.
  ExerciseInput sanitized() => ExerciseInput(
    name: name.trim(),
    muscleGroup: muscleGroup.trim(),
    sets: sets < 1 ? 1 : sets,
    repsMin: repsMin <= repsMax ? repsMin : repsMax,
    repsMax: repsMin <= repsMax ? repsMax : repsMin,
    weightLbs: weightLbs < 0 ? 0 : weightLbs,
    notes: notes.trim(),
  );
}

// ---- Historial y progreso ----

/// Lo que hiciste la última vez con un ejercicio (antes de una fecha dada).
class PreviousPerformance {
  const PreviousPerformance({required this.date, required this.sets});
  final DateTime date;
  final List<LoggedSet> sets;

  LoggedSet? setNumber(int n) {
    for (final s in sets) {
      if (s.setNumber == n) return s;
    }
    return null;
  }
}

class HistoryExercise {
  const HistoryExercise({
    required this.exerciseId,
    required this.name,
    required this.sets,
  });
  final int exerciseId;
  final String name;
  final List<LoggedSet> sets;

  double get topWeight =>
      sets.fold(0.0, (a, s) => s.weightLbs > a ? s.weightLbs : a);
  double get volume => sets.fold(0.0, (a, s) => a + s.reps * s.weightLbs);
}

class HistorySession {
  const HistorySession({
    required this.date,
    required this.dayName,
    required this.exercises,
  });
  final DateTime date;
  final String dayName;
  final List<HistoryExercise> exercises;
}

/// Mejor peso y volumen (reps x peso) de un ejercicio en una semana, comparado con la anterior.
class ExerciseProgress {
  const ExerciseProgress({
    required this.name,
    required this.topWeight,
    required this.volume,
    this.previousTopWeight,
    this.previousVolume,
  });
  final String name;
  final double topWeight, volume;
  final double? previousTopWeight, previousVolume;

  double? get topWeightDelta =>
      previousTopWeight == null ? null : topWeight - previousTopWeight!;
  double? get volumeDelta =>
      previousVolume == null ? null : volume - previousVolume!;
}

class WeekReport {
  const WeekReport({
    required this.weekStart,
    required this.sessions,
    required this.progress,
  });
  final DateTime weekStart; // lunes
  final List<HistorySession> sessions;
  final List<ExerciseProgress> progress;
}

// ---- Ajustes ----

enum AppThemeMode { system, light, dark }

enum AlarmSound { phone, beeps, bell, digital, siren, gong }

class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.restSeconds = 90,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.autoStartTimer = true,
    this.alarmSound = AlarmSound.phone,
  });

  final AppThemeMode themeMode;
  final int restSeconds;
  final bool soundEnabled, vibrationEnabled, autoStartTimer;
  final AlarmSound alarmSound;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    int? restSeconds,
    bool? soundEnabled,
    bool? vibrationEnabled,
    bool? autoStartTimer,
    AlarmSound? alarmSound,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    restSeconds: restSeconds ?? this.restSeconds,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    autoStartTimer: autoStartTimer ?? this.autoStartTimer,
    alarmSound: alarmSound ?? this.alarmSound,
  );
}
