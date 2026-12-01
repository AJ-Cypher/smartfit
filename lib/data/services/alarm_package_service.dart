import 'package:alarm/alarm.dart';
import '../../domain/entities/entities.dart';

import '../../domain/services/alarm_service.dart';

class AlarmPackageService implements AlarmService {
  static const _alarmId = 1;

   @override
  Future<void> schedule(
    DateTime at, {
    required AlarmSound tone,
    required bool sound,
    required bool vibrate,
  }) async {
    final now = DateTime.now();
    final when = at.isAfter(now) ? at : now.add(const Duration(seconds: 1));
    await Alarm.set(
      alarmSettings: AlarmSettings(
        id: _alarmId,
        dateTime: when,
        assetAudioPath: _audioPathFor(tone),
        loopAudio: false,
        vibrate: vibrate,
        androidFullScreenIntent: true,
        volumeSettings: VolumeSettings.fade(
          volume: sound ? 0.8 : 0.0,
          fadeDuration: const Duration(seconds: 1),
        ),
        notificationSettings: const NotificationSettings(
          title: 'Descanso terminado',
          body: 'Siguiente serie 💪',
          stopButton: 'Detener',
        ),
      ),
    );
  }

  /// null = sonido de alarma del teléfono.
  String? _audioPathFor(AlarmSound tone) => switch (tone) {
        AlarmSound.phone => null,
        AlarmSound.beeps => 'assets/sounds/beeps.wav',
        AlarmSound.bell => 'assets/sounds/bell.wav',
        AlarmSound.digital => 'assets/sounds/digital.wav',
        AlarmSound.siren => 'assets/sounds/siren.wav',
        AlarmSound.gong => 'assets/sounds/gong.wav',
      };

  @override
  Future<void> cancel() => Alarm.stop(_alarmId);
}
