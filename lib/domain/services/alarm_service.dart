/// Aviso al terminar el descanso entre series (sonido y/o vibración).
abstract class AlarmService {
  Future<void> schedule(DateTime at, {required bool sound, required bool vibrate});
  Future<void> cancel();
}
