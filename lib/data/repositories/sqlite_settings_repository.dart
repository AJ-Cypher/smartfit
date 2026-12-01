import 'package:sqflite/sqflite.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/app_database.dart';

class SqliteSettingsRepository implements SettingsRepository {
  SqliteSettingsRepository(this._database);
  final AppDatabase _database;

  @override
  Future<AppSettings> load() async {
    final db = await _database.db;
    final rows = await db.query('settings');
    final m = {
      for (final r in rows) r['setting_key'] as String: r['setting_value'] as String
    };
    return AppSettings(
      themeMode: AppThemeMode.values.firstWhere((t) => t.name == m['theme_mode'],
          orElse: () => AppThemeMode.system),
      restSeconds: int.tryParse(m['rest_seconds'] ?? '') ?? 90,
      soundEnabled: (m['sound'] ?? '1') == '1',
      vibrationEnabled: (m['vibration'] ?? '1') == '1',
      autoStartTimer: (m['auto_timer'] ?? '1') == '1',
      alarmSound: AlarmSound.values.firstWhere((s) => s.name == m['alarm_sound'],
          orElse: () => AlarmSound.bell),
    );
  }

  @override
  Future<void> save(AppSettings s) async {
    final db = await _database.db;
    final values = {
      'theme_mode': s.themeMode.name,
      'rest_seconds': '${s.restSeconds}',
      'sound': s.soundEnabled ? '1' : '0',
      'vibration': s.vibrationEnabled ? '1' : '0',
      'auto_timer': s.autoStartTimer ? '1' : '0',
      'alarm_sound': s.alarmSound.name,
    };
    final batch = db.batch();
    values.forEach((k, v) => batch.insert(
        'settings', {'setting_key': k, 'setting_value': v},
        conflictAlgorithm: ConflictAlgorithm.replace));
    await batch.commit(noResult: true);
  }
}
