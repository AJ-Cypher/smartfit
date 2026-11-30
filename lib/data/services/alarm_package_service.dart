import 'package:alarm/alarm.dart';

import '../../domain/services/alarm_service.dart';

class AlarmPackageService implements AlarmService {
  static const _alarmId = 1;

  @override
  Future<void> schedule(
    DateTime at, {
    required bool sound,
    required bool vibrate,
  }) async {
    final now = DateTime.now();
    final when = at.isAfter(now) ? at : now.add(const Duration(seconds: 1));
    await Alarm.set(
      alarmSettings: AlarmSettings(
        id: _alarmId,
        dateTime: when,
        assetAudioPath: null,
        loopAudio: false,
        vibrate: vibrate,
        androidFullScreenIntent: true,
        volumeSettings: VolumeSettings.fade(
          volume: sound ? 0.8 : 0.0,
          fadeDuration: const Duration(seconds: 1),
        ),
        notificationSettings: const NotificationSettings(
          title: 'Descanso terminado',
          body: 'Siguiente Serie 💪',
          stopButton: 'Detener',
        ),
      ),
    );
  }

  @override
  Future<void> cancel() => Alarm.stop(_alarmId);
}
