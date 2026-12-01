import 'package:sqflite/sqflite.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/app_database.dart';

class SqliteRoutineRepository implements RoutineRepository {
  SqliteRoutineRepository(this._database);
  final AppDatabase _database;

  static const _exercisesSql = '''
    SELECT re.id, re.day_id, re.exercise_id, re.sets, re.reps_min, re.reps_max,
           re.target_weight_lbs, re.notes, e.name, e.muscle_group
    FROM routine_exercises re JOIN exercises e ON e.id = re.exercise_id
    WHERE re.day_id = ? ORDER BY re.position''';

  RoutineExercise _toExercise(Map<String, Object?> m) => RoutineExercise(
        id: m['id'] as int,
        dayId: m['day_id'] as int,
        exerciseId: m['exercise_id'] as int,
        name: m['name'] as String,
        muscleGroup: (m['muscle_group'] as String?) ?? '',
        sets: m['sets'] as int,
        repsMin: m['reps_min'] as int,
        repsMax: m['reps_max'] as int,
        targetWeightLbs: (m['target_weight_lbs'] as num).toDouble(),
        notes: (m['notes'] as String?) ?? '',
      );

  Future<RoutineDay> _toDay(Database db, Map<String, Object?> m) async {
    final rows = await db.rawQuery(_exercisesSql, [m['id']]);
    return RoutineDay(
      id: m['id'] as int,
      name: m['name'] as String,
      weekday: m['weekday'] as int,
      exercises: rows.map(_toExercise).toList(),
    );
  }

  /// Busca el ejercicio por nombre o lo crea. Si se indica grupo muscular, lo actualiza.
  Future<int> _findOrCreateExercise(
      DatabaseExecutor db, String name, String group) async {
    final found =
        await db.query('exercises', where: 'name = ?', whereArgs: [name]);
    if (found.isNotEmpty) {
      final id = found.first['id'] as int;
      if (group.isNotEmpty) {
        await db.update('exercises', {'muscle_group': group},
            where: 'id = ?', whereArgs: [id]);
      }
      return id;
    }
    return db.insert('exercises', {'name': name, 'muscle_group': group});
  }

  @override
  Future<List<RoutineDay>> getRoutine() async {
    final db = await _database.db;
    final days = await db.query('routine_days', orderBy: 'weekday');
    return [for (final d in days) await _toDay(db, d)];
  }

  @override
  Future<RoutineDay?> getDayForWeekday(int weekday) async {
    final db = await _database.db;
    final rows = await db.query('routine_days',
        where: 'weekday = ?', whereArgs: [weekday], limit: 1);
    return rows.isEmpty ? null : _toDay(db, rows.first);
  }

  @override
  Future<void> updateExercise(int entryId, ExerciseInput i) async {
    final db = await _database.db;
    await db.transaction((txn) async {
      // Si cambia el nombre, esta entrada apunta al ejercicio nuevo (o ya existente).
      final exId = await _findOrCreateExercise(txn, i.name, i.muscleGroup);
      await txn.update(
          'routine_exercises',
          {
            'exercise_id': exId,
            'sets': i.sets,
            'reps_min': i.repsMin,
            'reps_max': i.repsMax,
            'target_weight_lbs': i.weightLbs,
            'notes': i.notes,
          },
          where: 'id = ?',
          whereArgs: [entryId]);
    });
  }

  @override
  Future<void> addExercise(int dayId, ExerciseInput i) async {
    final db = await _database.db;
    await db.transaction((txn) async {
      final exId = await _findOrCreateExercise(txn, i.name, i.muscleGroup);
      final pos = await txn.rawQuery(
          'SELECT COALESCE(MAX(position), -1) + 1 AS p FROM routine_exercises WHERE day_id = ?',
          [dayId]);
      await txn.insert('routine_exercises', {
        'day_id': dayId,
        'exercise_id': exId,
        'position': pos.first['p'],
        'sets': i.sets,
        'reps_min': i.repsMin,
        'reps_max': i.repsMax,
        'target_weight_lbs': i.weightLbs,
        'notes': i.notes,
      });
    });
  }

  @override
  Future<void> deleteExercise(int entryId) async {
    final db = await _database.db;
    await db.delete('routine_exercises', where: 'id = ?', whereArgs: [entryId]);
  }

  @override
  Future<void> reorderExercises(int dayId, List<int> orderedEntryIds) async {
    final db = await _database.db;
    await db.transaction((txn) async {
      for (var position = 0; position < orderedEntryIds.length; position++) {
        await txn.update(
          'routine_exercises',
          {'position': position},
          where: 'id = ? AND day_id = ?',
          whereArgs: [orderedEntryIds[position], dayId],
        );
      }
    });
  }

  @override
  Future<void> moveDayToWeekday(int dayId, int weekday) async {
    final db = await _database.db;
    await db.transaction((txn) async {
      final cur = await txn.query('routine_days',
          columns: ['weekday'], where: 'id = ?', whereArgs: [dayId]);
      if (cur.isEmpty) return;
      final from = cur.first['weekday'] as int;
      if (from == weekday) return;
      // La sesión que ocupaba el día destino pasa al día de origen (intercambio).
      await txn.update('routine_days', {'weekday': from},
          where: 'weekday = ? AND id != ?', whereArgs: [weekday, dayId]);
      await txn.update('routine_days', {'weekday': weekday},
          where: 'id = ?', whereArgs: [dayId]);
    });
  }

  @override
  Future<void> renameDay(int dayId, String name) async {
    final db = await _database.db;
    await db.update('routine_days', {'name': name},
        where: 'id = ?', whereArgs: [dayId]);
  }

  @override
  Future<int> createDay(int weekday, String name) async {
    final db = await _database.db;
    return db.insert('routine_days', {'name': name, 'weekday': weekday});
  }

  @override
  Future<void> deleteDay(int dayId) async {
    final db = await _database.db;
    await db.transaction((txn) async {
      await txn.delete('routine_exercises',
          where: 'day_id = ?', whereArgs: [dayId]);
      await txn.delete('routine_days', where: 'id = ?', whereArgs: [dayId]);
    });
  }

  @override
  Future<List<MuscleVolume>> getWeeklyVolume() async {
    final db = await _database.db;
    final rows = await db.rawQuery('''
      SELECT COALESCE(NULLIF(TRIM(e.muscle_group), ''), 'Sin grupo') AS g,
             e.id AS exercise_id, e.name AS name,
             d.weekday AS weekday, re.sets AS sets
      FROM routine_exercises re
      JOIN exercises e ON e.id = re.exercise_id
      JOIN routine_days d ON d.id = re.day_id
      ORDER BY d.weekday, re.position''');

    final groupNames = <String, String>{}; // grupo en minúsculas -> nombre a mostrar
    final exerciseNames = <int, String>{};
    // grupo -> ejercicio -> día de la semana -> series
    final sets = <String, Map<int, Map<int, int>>>{};
    for (final r in rows) {
      final g = r['g'] as String;
      final key = g.toLowerCase();
      groupNames.putIfAbsent(key, () => g);
      final exId = r['exercise_id'] as int;
      exerciseNames[exId] = r['name'] as String;
      final perDay = sets.putIfAbsent(key, () => {}).putIfAbsent(exId, () => {});
      final day = r['weekday'] as int;
      perDay[day] = (perDay[day] ?? 0) + (r['sets'] as int);
    }

    final result = [
      for (final key in sets.keys)
        MuscleVolume(
          muscleGroup: groupNames[key]!,
          exercises: [
            for (final e in sets[key]!.entries)
              ExerciseVolume(
                name: exerciseNames[e.key]!,
                days: [
                  for (final d in (e.value.keys.toList()..sort()))
                    DaySets(weekday: d, sets: e.value[d]!)
                ],
              )
          ]..sort((a, b) => b.sets.compareTo(a.sets)),
        )
    ]..sort((a, b) => b.weeklySets.compareTo(a.weeklySets));
    return result;
  }
}
