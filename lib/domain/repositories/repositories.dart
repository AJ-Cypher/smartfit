import '../entities/entities.dart';

abstract class RoutineRepository {
  Future<List<RoutineDay>> getRoutine();
  Future<RoutineDay?> getDayForWeekday(int weekday);
  Future<void> updateExercise(int entryId, ExerciseInput input);
  Future<void> addExercise(int dayId, ExerciseInput input);
  Future<void> deleteExercise(int entryId);
  Future<void> reorderExercises(int dayId, List<int> orderedEntryIds);

  /// Mueve la sesión a ese día de la semana. Si ya había otra sesión, se intercambian.
  Future<void> moveDayToWeekday(int dayId, int weekday);
  Future<void> renameDay(int dayId, String name);
  Future<int> createDay(int weekday, String name);
  Future<void> deleteDay(int dayId);
  Future<List<MuscleVolume>> getWeeklyVolume();
}

abstract class WorkoutRepository {
  Future<int?> findSession(int dayId, DateTime date);
  Future<int> getOrCreateSession(int dayId, DateTime date);
  Future<List<LoggedSet>> getLoggedSets(int sessionId);
  Future<void> logSet(int sessionId, LoggedSet set);
  Future<void> undoSet(int sessionId, int exerciseId, int setNumber);

  /// Última sesión anterior a [before] en la que se hizo cada ejercicio.
  Future<Map<int, PreviousPerformance>> getPerformanceBetween(
    List<int> exerciseIds, DateTime start, DateTime end
  );

  /// Sesiones con series registradas entre dos fechas (ambas incluidas).
  Future<List<HistorySession>> getSessionsBetween(DateTime start, DateTime end);
}

abstract class SettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}
