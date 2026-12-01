import '../../domain/entities/entities.dart';

extension AlarmSoundLabel on AlarmSound {
  String get label => switch (this) {
        AlarmSound.phone => 'Sonido del teléfono',
        AlarmSound.beeps => 'Pitidos',
        AlarmSound.bell => 'Campana',
        AlarmSound.digital => 'Digital',
        AlarmSound.siren => 'Sirena',
        AlarmSound.gong => 'Gong',
      };
}