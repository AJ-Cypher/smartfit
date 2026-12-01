import 'package:flutter/foundation.dart';
import '../../domain/entities/entities.dart';
import '../../injection.dart';

class RoutineController extends ChangeNotifier {
  RoutineController(this._d);
  final AppDependencies _d;

  List<RoutineDay> days = [];

  Future<void> load() async {
    days = await _d.getRoutine();
    notifyListeners();
  }

  Future<void> updateExercise(int entryId, ExerciseInput input) async {
    await _d.updateExercise(entryId, input);
    await load();
  }

  Future<void> addExercise(int dayId, ExerciseInput input) async {
    await _d.addExercise(dayId, input);
    await load();
  }

  Future<void> deleteExercise(int entryId) async {
    await _d.deleteExercise(entryId);
    await load();
  }

  Future<void> moveDay(int dayId, int weekday) async {
    await _d.moveDay(dayId, weekday);
    await load();
  }

  /// Sesión asignada a ese día de la semana, o null si es día de descanso.
  RoutineDay? dayFor(int weekday) {
    for (final d in days) {
      if (d.weekday == weekday) return d;
    }
    return null;
  }

  Future<int> createDay(int weekday, String name) async {
    final id = await _d.createDay(weekday, name);
    await load();
    return id;
  }

  Future<void> deleteDay(int dayId) async {
    await _d.deleteDay(dayId);
    await load();
  }

  Future<void> renameDay(int dayId, String name) async {
    await _d.renameDay(dayId, name);
    await load();
  }

    /// Reordena en pantalla al instante y luego guarda el nuevo orden.
  Future<void> reorderExercises(int dayId, int oldIndex, int newIndex) async {
    final day = days.firstWhere((d) => d.id == dayId);
    final reordered = [...day.exercises];
    final moved = reordered.removeAt(oldIndex);
    final targetIndex = newIndex > oldIndex ? newIndex - 1 : newIndex;
    reordered.insert(targetIndex, moved);

    days = [for (final d in days) d.id == dayId ? d.withExercises(reordered) : d];
    notifyListeners();
    await _d.reorderExercises(dayId, [for (final e in reordered) e.id]);
  }
}
