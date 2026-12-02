import '../entities/entities.dart';
import '../repositories/repositories.dart';
import '../services/alarm_service.dart';

// ---- Rutina ----
class GetRoutine {
  const GetRoutine(this._repo);
  final RoutineRepository _repo;
  Future<List<RoutineDay>> call() => _repo.getRoutine();
}

class GetDayForWeekday {
  const GetDayForWeekday(this._repo);
  final RoutineRepository _repo;
  Future<RoutineDay?> call(int weekday) => _repo.getDayForWeekday(weekday);
}

class UpdateExercise {
  const UpdateExercise(this._repo);
  final RoutineRepository _repo;
  Future<void> call(int entryId, ExerciseInput input) {
    final clean = input.sanitized();
    if (clean.name.isEmpty) throw ArgumentError('El nombre es obligatorio');
    return _repo.updateExercise(entryId, clean);
  }
}



class AddExercise {
  const AddExercise(this._repo);
  final RoutineRepository _repo;
  Future<void> call(int dayId, ExerciseInput input) {
    final clean = input.sanitized();
    if (clean.name.isEmpty) throw ArgumentError('El nombre es obligatorio');
    return _repo.addExercise(dayId, clean);
  }
}

class DeleteExercise {
  const DeleteExercise(this._repo);
  final RoutineRepository _repo;
  Future<void> call(int entryId) => _repo.deleteExercise(entryId);
}

class MoveDayToWeekday {
  const MoveDayToWeekday(this._repo);
  final RoutineRepository _repo;
  Future<void> call(int dayId, int weekday) =>
      _repo.moveDayToWeekday(dayId, weekday);
}

class RenameDay {
  const RenameDay(this._repo);
  final RoutineRepository _repo;
  Future<void> call(int dayId, String name) {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError('El nombre es obligatorio');
    return _repo.renameDay(dayId, clean);
  }
}

class CreateDay {
  const CreateDay(this._repo);
  final RoutineRepository _repo;
  Future<int> call(int weekday, String name) {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError('El nombre es obligatorio');
    return _repo.createDay(weekday, clean);
  }
}

class DeleteDay {
  const DeleteDay(this._repo);
  final RoutineRepository _repo;
  Future<void> call(int dayId) => _repo.deleteDay(dayId);
}

class GetWeeklyVolume {
  const GetWeeklyVolume(this._repo);
  final RoutineRepository _repo;
  Future<List<MuscleVolume>> call() => _repo.getWeeklyVolume();
}

// ---- Entrenamientos ----
class FindSession {
  const FindSession(this._repo);
  final WorkoutRepository _repo;
  Future<int?> call(int dayId, DateTime date) => _repo.findSession(dayId, date);
}

class GetOrCreateSession {
  const GetOrCreateSession(this._repo);
  final WorkoutRepository _repo;
  Future<int> call(int dayId, DateTime date) =>
      _repo.getOrCreateSession(dayId, date);
}

class GetLoggedSets {
  const GetLoggedSets(this._repo);
  final WorkoutRepository _repo;
  Future<List<LoggedSet>> call(int sessionId) => _repo.getLoggedSets(sessionId);
}

class LogSet {
  const LogSet(this._repo);
  final WorkoutRepository _repo;
  Future<void> call(int sessionId, LoggedSet set) =>
      _repo.logSet(sessionId, set);
}

class GetLastWeekPerformance{
  const GetLastWeekPerformance(this._repo);
  final WorkoutRepository _repo;

  Future<Map<int, PreviousPerformance>> call(
    List<int> exerciseIds, DateTime date) {
      final thisMonday = 
          DateTime(date.year, date.month, date.day - (date.weekday - 1));
      final lastMonday =
          DateTime(thisMonday.year, thisMonday.month, thisMonday.day - 7);
      final lastSunday =
          DateTime(thisMonday.year, thisMonday.month, thisMonday.day - 1);
      return _repo.getPerformanceBetween(exerciseIds, lastMonday, lastSunday);
    }
}

/// Arma el reporte de una semana (lunes a domingo) y lo compara con la anterior.
class GetWeekReport {
  const GetWeekReport(this._repo);
  final WorkoutRepository _repo;

  DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

  Map<int, ({String name, double top, double volume})> _totals(
      List<HistorySession> sessions) {
    final totals = <int, ({String name, double top, double volume})>{};
    for (final s in sessions) {
      for (final e in s.exercises) {
        final prev = totals[e.exerciseId];
        totals[e.exerciseId] = (
          name: e.name,
          top: prev == null || e.topWeight > prev.top ? e.topWeight : prev.top,
          volume: (prev?.volume ?? 0) + e.volume,
        );
      }
    }
    return totals;
  }

  Future<WeekReport> call(DateTime weekStart) async {
    final sessions =
        await _repo.getSessionsBetween(weekStart, _addDays(weekStart, 6));
    final previous = await _repo.getSessionsBetween(
        _addDays(weekStart, -7), _addDays(weekStart, -1));
    final now = _totals(sessions);
    final before = _totals(previous);
    final progress = [
      for (final e in now.entries)
        ExerciseProgress(
          name: e.value.name,
          topWeight: e.value.top,
          volume: e.value.volume,
          previousTopWeight: before[e.key]?.top,
          previousVolume: before[e.key]?.volume,
        )
    ]..sort((a, b) => b.volume.compareTo(a.volume));
    return WeekReport(weekStart: weekStart, sessions: sessions, progress: progress);
  }
}

// ---- Ajustes y alarma ----
class GetSettings {
  const GetSettings(this._repo);
  final SettingsRepository _repo;
  Future<AppSettings> call() => _repo.load();
}

class SaveSettings {
  const SaveSettings(this._repo);
  final SettingsRepository _repo;
  Future<void> call(AppSettings settings) {
    final clamped = settings.copyWith(
        restSeconds: settings.restSeconds.clamp(5, 600).toInt());
    return _repo.save(clamped);
  }
}

class ScheduleRestAlarm {
  const ScheduleRestAlarm(this._alarm);
  final AlarmService _alarm;

  Future<void> call(
    DateTime at, {
    required AlarmSound tone,
    required bool sound,
    required bool vibrate,
  }) =>
      _alarm.schedule(at, tone: tone, sound: sound, vibrate: vibrate);
}

class CancelRestAlarm {
  const CancelRestAlarm(this._alarm);
  final AlarmService _alarm;
  Future<void> call() => _alarm.cancel();
}

class ReorderExercises {
  const ReorderExercises(this._repo);
  final RoutineRepository _repo;
  Future<void> call(int dayId, List<int> orderedEntryIds) =>
      _repo.reorderExercises(dayId, orderedEntryIds);
}

class UndoSet {
  const UndoSet(this._repo);
  final WorkoutRepository _repo;

  Future<void> call(int sessionId, int exerciseId, int setNumber) =>
      _repo.undoSet(sessionId, exerciseId, setNumber);
}

