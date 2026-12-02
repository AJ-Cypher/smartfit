import 'package:sqflite/sqflite.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/app_database.dart';

class SqliteWorkoutRepository implements WorkoutRepository {
  SqliteWorkoutRepository(this._database);
  final AppDatabase _database;

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<int?> findSession(int dayId, DateTime date) async {
    final db = await _database.db;
    final rows = await db.query('workout_sessions',
        where: 'day_id = ? AND date = ?',
        whereArgs: [dayId, _dateKey(date)],
        limit: 1);
    return rows.isEmpty ? null : rows.first['id'] as int;
  }

  @override
  Future<int> getOrCreateSession(int dayId, DateTime date) async {
    final existing = await findSession(dayId, date);
    if (existing != null) return existing;
    final db = await _database.db;
    return db.insert(
        'workout_sessions', {'day_id': dayId, 'date': _dateKey(date)});
  }

  @override
  Future<List<LoggedSet>> getLoggedSets(int sessionId) async {
    final db = await _database.db;
    final rows = await db
        .query('set_logs', where: 'session_id = ?', whereArgs: [sessionId]);
    return [
      for (final r in rows)
        LoggedSet(
          exerciseId: r['exercise_id'] as int,
          setNumber: r['set_number'] as int,
          reps: r['reps'] as int,
          weightLbs: (r['weight_lbs'] as num).toDouble(),
        )
    ];
  }

  @override
  Future<void> logSet(int sessionId, LoggedSet set) async {
    final db = await _database.db;
    await db.insert(
        'set_logs',
        {
          'session_id': sessionId,
          'exercise_id': set.exerciseId,
          'set_number': set.setNumber,
          'reps': set.reps,
          'weight_lbs': set.weightLbs,
        },
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> undoSet(int sessionId, int exerciseId, int setNumber) async {
    final db = await _database.db;
    await db.delete('set_logs',
        where: 'session_id = ? AND exercise_id = ? AND set_number = ?',
        whereArgs: [sessionId, exerciseId, setNumber]);
    // Si la sesión se quedó sin series, se elimina para no dejar entrenos vacíos.
    final left = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM set_logs WHERE session_id = ?', [sessionId]));
    if (left == 0) {
      await db.delete('workout_sessions',
          where: 'id = ?', whereArgs: [sessionId]);
    }
  }

  @override
  Future<Map<int, PreviousPerformance>> getPerformanceBetween(
      List<int> exerciseIds, DateTime start, DateTime end) async {
    if (exerciseIds.isEmpty) return {};
    final db = await _database.db;
    final marks = List.filled(exerciseIds.length, '?').join(',');
    final rows = await db.rawQuery('''
      SELECT s.date AS date, l.exercise_id AS exercise_id, l.set_number AS set_number,
             l.reps AS reps, l.weight_lbs AS weight
      FROM set_logs l JOIN workout_sessions s ON s.id = l.session_id
      WHERE l.exercise_id IN ($marks) AND s.date >= ? AND s.date <= ?
      ORDER BY s.date DESC, l.set_number''', [...exerciseIds, _dateKey(start), _dateKey(end)]);

    final latestDate = <int, String>{};
    final sets = <int, List<LoggedSet>>{};
    for (final r in rows) {
      final exId = r['exercise_id'] as int;
      final date = r['date'] as String;
      latestDate.putIfAbsent(exId, () => date);
      if (latestDate[exId] != date) continue; // solo la sesión más reciente
      sets.putIfAbsent(exId, () => []).add(LoggedSet(
            exerciseId: exId,
            setNumber: r['set_number'] as int,
            reps: r['reps'] as int,
            weightLbs: (r['weight'] as num).toDouble(),
          ));
    }
    return {
      for (final e in sets.entries)
        e.key: PreviousPerformance(
            date: DateTime.parse(latestDate[e.key]!), sets: e.value)
    };
  }

  @override
  Future<List<HistorySession>> getSessionsBetween(
      DateTime start, DateTime end) async {
    final db = await _database.db;
    final rows = await db.rawQuery('''
      SELECT s.id AS session_id, s.date AS date,
             COALESCE(d.name, 'Sesión') AS day_name,
             l.exercise_id AS exercise_id, e.name AS name,
             l.set_number AS set_number, l.reps AS reps, l.weight_lbs AS weight
      FROM workout_sessions s
      JOIN set_logs l ON l.session_id = s.id
      JOIN exercises e ON e.id = l.exercise_id
      LEFT JOIN routine_days d ON d.id = s.day_id
      WHERE s.date >= ? AND s.date <= ?
      ORDER BY s.date, s.id, l.id''', [_dateKey(start), _dateKey(end)]);

    final info = <int, (DateTime, String)>{};
    final bySession = <int, Map<int, List<LoggedSet>>>{};
    final names = <int, String>{};
    for (final r in rows) {
      final sid = r['session_id'] as int;
      final exId = r['exercise_id'] as int;
      info.putIfAbsent(
          sid, () => (DateTime.parse(r['date'] as String), r['day_name'] as String));
      names[exId] = r['name'] as String;
      bySession.putIfAbsent(sid, () => {}).putIfAbsent(exId, () => []).add(
          LoggedSet(
            exerciseId: exId,
            setNumber: r['set_number'] as int,
            reps: r['reps'] as int,
            weightLbs: (r['weight'] as num).toDouble(),
          ));
    }
    return [
      for (final e in info.entries)
        HistorySession(
          date: e.value.$1,
          dayName: e.value.$2,
          exercises: [
            for (final x in bySession[e.key]!.entries)
              HistoryExercise(exerciseId: x.key, name: names[x.key]!, sets: x.value)
          ],
        )
    ];
  }
}
