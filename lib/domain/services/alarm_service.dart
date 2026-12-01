import '../entities/entities.dart';

abstract class AlarmService {
  Future<void> schedule(
    DateTime at, {
    required AlarmSound tone,
    required bool sound,
    required bool vibrate,
  });

  Future<void> cancel(); 
}