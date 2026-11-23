import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'seed_routine.dart';

/// Abre la base SQLite, crea el esquema y carga la rutina inicial.
class AppDatabase {
  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async => openDatabase(
        join(await getDatabasesPath(), 'smartfit.db'),
        version: 3,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );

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
    await _createSettingsTable(db);
    await _seed(db);
  }

  Future<void> _createSettingsTable(Database db) => db.execute('''
    CREATE TABLE IF NOT EXISTS settings(
      setting_key TEXT PRIMARY KEY,
      setting_value TEXT NOT NULL)''');

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      // v3: ajustes de la app (tema, temporizador, sonido)
      await _createSettingsTable(db);
    }
    if (oldVersion < 2) {
      // v2: el nombre de la sesión ya no incluye el día ("Martes - Pull" -> "Pull"),
      // porque ahora el día se puede cambiar.
      for (final w in [
        'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'
      ]) {
        await db.rawUpdate(
            'UPDATE routine_days SET name = substr(name, ?) WHERE name LIKE ?',
            [w.length + 4, '$w - %']);
      }
    }
  }

  Future<void> _seed(Database db) async {
    final exerciseIds = <String, int>{};
    for (final day in seedRoutine) {
      final dayId = await db.insert(
          'routine_days', {'name': day['name'], 'weekday': day['weekday']});
      var pos = 0;
      for (final ex in day['exercises'] as List) {
        final name = ex['name'] as String;
        final exId = exerciseIds[name] ??= await db
            .insert('exercises', {'name': name, 'muscle_group': ex['group']});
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
}
