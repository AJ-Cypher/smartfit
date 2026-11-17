import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'seed_routine.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'smartfit.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''CREATE TABLE exercises(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      muscle_group TEXT)''');
    await db.execute('''CREATE TABLE routine_days(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      weekday INTEGER NOT NULL)''');
    await db.execute('''CREATE TABLE routine_exercises(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      day_id INTEGER NOT NULL REFERENCES routine_days(id) ON DELETE CASCADE,
      exercise_id INTEGER NOT NULL REFERENCES exercises(id),
      position INTEGER NOT NULL,
      sets INTEGER NOT NULL,
      reps_min INTEGER NOT NULL,
      reps_max INTEGER NOT NULL,
      target_weight_lbs REAL NOT NULL,
      notes TEXT)''');
    await db.execute('''CREATE TABLE workout_sessions(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      day_id INTEGER NOT NULL REFERENCES routine_days(id),
      date TEXT NOT NULL)''');
    await db.execute('''CREATE TABLE set_logs(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      session_id INTEGER NOT NULL REFERENCES workout_sessions(id) ON DELETE CASCADE,
      exercise_id INTEGER NOT NULL REFERENCES exercises(id),
      set_number INTEGER NOT NULL,
      reps INTEGER NOT NULL,
      weight_lbs REAL NOT NULL,
      UNIQUE(session_id, exercise_id, set_number))''');
    await _seed(db);
  }

  Future<void> _seed(Database db) async {
    final exerciseIds = <String, int>{};
    for (final day in seedRoutine) {
      final dayId = await db.insert('routine_days',
          {'name': day['name'], 'weekday': day['weekday']});
      var pos = 0;
      for (final ex in day['exercises'] as List) {
        final name = ex['name'] as String;
        final exId = exerciseIds[name] ??= await db.insert(
            'exercises', {'name': name, 'muscle_group': ex['group']});
        await db.insert('routine_exercises', {
          'day_id': dayId,
          'exercise_id': exId,
          'position': pos++,
          'sets': ex['sets'],
          'reps_min': ex['repsMin'],
          'reps_max': ex['repsMax'],
          'target_weight_lbs': ex['weight'],
          'notes': ex['notes'],
        });
      }
    }
  }

  // ---- Consultas ----
  Future<Map<String, Object?>?> dayForWeekday(int weekday) async {
    final rows = await (await db)
        .query('routine_days', where: 'weekday = ?', whereArgs: [weekday]);
    return rows.isEmpty ? null : rows.first;
  }

  Future<List<Map<String, Object?>>> dayExercises(int dayId) async {
    return (await db).rawQuery('''
      SELECT re.*, e.name, e.muscle_group
      FROM routine_exercises re JOIN exercises e ON e.id = re.exercise_id
      WHERE re.day_id = ? ORDER BY re.position''', [dayId]);
  }

  Future<int> sessionFor(int dayId, String date) async {
    final d = await db;
    final rows = await d.query('workout_sessions',
        where: 'day_id = ? AND date = ?', whereArgs: [dayId, date]);
    if (rows.isNotEmpty) return rows.first['id'] as int;
    return d.insert('workout_sessions', {'day_id': dayId, 'date': date});
  }

  Future<Map<String, Map<String, Object?>>> loggedSets(int sessionId) async {
    final rows = await (await db)
        .query('set_logs', where: 'session_id = ?', whereArgs: [sessionId]);
    return {for (final r in rows) '${r['exercise_id']}-${r['set_number']}': r};
  }

  Future<void> saveSet(int sessionId, int exerciseId, int setNumber, int reps,
      double weight) async {
    await (await db).insert(
        'set_logs',
        {
          'session_id': sessionId,
          'exercise_id': exerciseId,
          'set_number': setNumber,
          'reps': reps,
          'weight_lbs': weight,
        },
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteSet(int sessionId, int exerciseId, int setNumber) async {
    await (await db).delete('set_logs',
        where: 'session_id = ? AND exercise_id = ? AND set_number = ?',
        whereArgs: [sessionId, exerciseId, setNumber]);
  }

  // ---- Edición de rutina ----
  Future<List<Map<String, Object?>>> allDays() async =>
      (await db).query('routine_days', orderBy: 'weekday');

  Future<void> updateRoutineExercise(int id,
      {required int sets,
      required int repsMin,
      required int repsMax,
      required double weight,
      required String notes}) async {
    await (await db).update(
        'routine_exercises',
        {
          'sets': sets,
          'reps_min': repsMin,
          'reps_max': repsMax,
          'target_weight_lbs': weight,
          'notes': notes,
        },
        where: 'id = ?',
        whereArgs: [id]);
  }

  Future<void> addRoutineExercise(int dayId,
      {required String name,
      required String group,
      required int sets,
      required int repsMin,
      required int repsMax,
      required double weight,
      required String notes}) async {
    final d = await db;
    final found =
        await d.query('exercises', where: 'name = ?', whereArgs: [name]);
    final exId = found.isNotEmpty
        ? found.first['id'] as int
        : await d.insert('exercises', {'name': name, 'muscle_group': group});
    final maxPos = await d.rawQuery(
        'SELECT COALESCE(MAX(position), -1) AS m FROM routine_exercises WHERE day_id = ?',
        [dayId]);
    await d.insert('routine_exercises', {
      'day_id': dayId,
      'exercise_id': exId,
      'position': (maxPos.first['m'] as int) + 1,
      'sets': sets,
      'reps_min': repsMin,
      'reps_max': repsMax,
      'target_weight_lbs': weight,
      'notes': notes,
    });
  }

  Future<void> deleteRoutineExercise(int id) async {
    await (await db)
        .delete('routine_exercises', where: 'id = ?', whereArgs: [id]);
  }
}