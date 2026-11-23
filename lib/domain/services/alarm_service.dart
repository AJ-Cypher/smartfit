/// Aviso al terminar el descanso entre series (sonido y/o vibración).
abstract class AlarmService {
  Future<void> ring({required bool sound, required bool vibrate});
}
