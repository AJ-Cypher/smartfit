import 'data/datasources/app_database.dart';
import 'data/repositories/sqlite_settings_repository.dart';
import 'data/services/alarm_package_service.dart';
import 'data/repositories/sqlite_routine_repository.dart';
import 'data/repositories/sqlite_workout_repository.dart';
import 'domain/repositories/repositories.dart';
import 'domain/services/alarm_service.dart';
import 'domain/usecases/usecases.dart';

/// Raíz de composición: único lugar donde se conectan las capas.
class AppDependencies {
  AppDependencies._(RoutineRepository r, WorkoutRepository w,
      SettingsRepository st, AlarmService alarm)
      : getRoutine = GetRoutine(r),
        getDayForWeekday = GetDayForWeekday(r),
        updateExercise = UpdateExercise(r),
        addExercise = AddExercise(r),
        deleteExercise = DeleteExercise(r),
        moveDay = MoveDayToWeekday(r),
        renameDay = RenameDay(r),
        reorderExercises = ReorderExercises(r),
        createDay = CreateDay(r),
        deleteDay = DeleteDay(r),
        getWeeklyVolume = GetWeeklyVolume(r),
        findSession = FindSession(w),
        getOrCreateSession = GetOrCreateSession(w),
        getLoggedSets = GetLoggedSets(w),
        logSet = LogSet(w),
        undoSet = UndoSet(w),
        getPreviousPerformance = GetPreviousPerformance(w),
        getWeekReport = GetWeekReport(w),
        getSettings = GetSettings(st),
        saveSettings = SaveSettings(st),
        scheduleRestAlarm = ScheduleRestAlarm(alarm),
        cancelRestAlarm = CancelRestAlarm(alarm);

  factory AppDependencies.create() {
    final database = AppDatabase();
    return AppDependencies._(
      SqliteRoutineRepository(database),
      SqliteWorkoutRepository(database),
      SqliteSettingsRepository(database),
      AlarmPackageService(),
    );
  }

  final GetRoutine getRoutine;
  final GetDayForWeekday getDayForWeekday;
  final UpdateExercise updateExercise;
  final AddExercise addExercise;
  final DeleteExercise deleteExercise;
  final MoveDayToWeekday moveDay;
  final RenameDay renameDay;
  final CreateDay createDay;
  final DeleteDay deleteDay;
  final GetWeeklyVolume getWeeklyVolume;
  final FindSession findSession;
  final GetOrCreateSession getOrCreateSession;
  final GetLoggedSets getLoggedSets;
  final LogSet logSet;
  final UndoSet undoSet;
  final GetPreviousPerformance getPreviousPerformance;
  final GetWeekReport getWeekReport;
  final GetSettings getSettings;
  final SaveSettings saveSettings;
  final ScheduleRestAlarm scheduleRestAlarm;
  final CancelRestAlarm cancelRestAlarm;
  final ReorderExercises reorderExercises;

}
