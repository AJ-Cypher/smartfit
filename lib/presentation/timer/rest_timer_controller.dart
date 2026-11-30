import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

enum RestTimerState { idle, running, finished }

/// Cuenta atrás del descanso entre series. Usa la hora de fin (no un contador),
/// así el tiempo restante es correcto aunque la app se pause un momento.
class RestTimerController extends ChangeNotifier {
  RestTimerController({
    required Future<void> Function(DateTime end) onSchedule,
    required Future<void> Function() onCancel,
  }) : _onSchedule = onSchedule,
       _onCancel = onCancel;

  final Future<void> Function(DateTime end) _onSchedule;
  final Future<void> Function() _onCancel;

  RestTimerState state = RestTimerState.idle;
  int totalSeconds = 0;
  DateTime? _end;
  Timer? _ticker;
  Timer? _hideTimer;

  int get remainingSeconds => _end == null
      ? 0
      : max(0, (_end!.difference(DateTime.now()).inMilliseconds / 1000).ceil());

  void start(int seconds) {
    _cancel();
    totalSeconds = seconds;
    _end = DateTime.now().add(Duration(seconds: seconds));
    state = RestTimerState.running;
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
    _onSchedule(_end!);
    notifyListeners();
  }

  void adjust(int deltaSeconds) {
    if (state != RestTimerState.running) return;
    _end = _end!.add(Duration(seconds: deltaSeconds));
    totalSeconds = max(1, totalSeconds + deltaSeconds);
    if (remainingSeconds <= 0) {
      _onSchedule(DateTime.now().add(const Duration(seconds: 1)));
      _finish();
    } else {
      _onSchedule(_end!); // reprograma la alarma con el nuevo tiempo
      notifyListeners();
    }
  }

  void stop() {
    _cancel();
    state = RestTimerState.idle;
    _onCancel(); // cancela la alarma y detiene el sonido
    notifyListeners();
  }

  void _tick() {
    if (remainingSeconds <= 0) {
      _finish();
    } else {
      notifyListeners();
    }
  }

  void _finish() {
    _cancel();
    state = RestTimerState.finished;
    notifyListeners(); // el sonido lo reproduce la alarma del sistema
    _hideTimer = Timer(const Duration(seconds: 8), stop);
  }

  void _cancel() {
    _ticker?.cancel();
    _hideTimer?.cancel();
    _ticker = null;
    _hideTimer = null;
    _end = null;
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }
}
