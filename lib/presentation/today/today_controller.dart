import 'package:flutter/foundation.dart';
import '../../domain/entities/entities.dart';
import '../../injection.dart';

class TodayController extends ChangeNotifier {
  TodayController(this._d);
  final AppDependencies _d;

  RoutineDay? day;
  Map<String, LoggedSet> logged = {};
  Map<int, PreviousPerformance> previous = {}; // exerciseId -> la vez anterior
  Set<int> trainingDays = {}; // días de la semana que tienen sesión
  int weekday = DateTime.now().weekday; // 1 = lunes ... 7 = domingo
  bool loading = true;
  int? _sessionId;

  /// Fecha real del día que se está viendo (dentro de la semana actual).
  DateTime get viewedDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - (now.weekday - weekday));
  }

  int get totalSets => day?.exercises.fold<int>(0, (a, e) => a + e.sets) ?? 0;
  int get doneSets => logged.length;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    trainingDays = {for (final d in await _d.getRoutine()) d.weekday};
    day = await _d.getDayForWeekday(weekday);
    final date = viewedDate;
    _sessionId = day == null ? null : await _d.findSession(day!.id, date);
    previous = day == null
        ? {}
        : await _d.getPreviousPerformance(
            [for (final e in day!.exercises) e.exerciseId], date);
    await _loadLogged();
    loading = false;
    notifyListeners();
  }

  Future<void> _loadLogged() async {
    final sets = _sessionId == null
        ? <LoggedSet>[]
        : await _d.getLoggedSets(_sessionId!);
    logged = {for (final s in sets) s.key: s};
  }

  void selectWeekday(int w) {
    weekday = w;
    load();
  }

  Future<void> save(int exerciseId, int setNumber, int reps, double weight) async {
    // La sesión se crea al registrar la primera serie, no al abrir la pantalla.
    _sessionId ??= await _d.getOrCreateSession(day!.id, viewedDate);
    await _d.logSet(
        _sessionId!,
        LoggedSet(
            exerciseId: exerciseId,
            setNumber: setNumber,
            reps: reps,
            weightLbs: weight));
    await _loadLogged();
    notifyListeners();
  }

  Future<void> undo(int exerciseId, int setNumber) async {
    await _d.undoSet(_sessionId!, exerciseId, setNumber);
    _sessionId = await _d.findSession(day!.id, viewedDate);
    await _loadLogged();
    notifyListeners();
  }
}
