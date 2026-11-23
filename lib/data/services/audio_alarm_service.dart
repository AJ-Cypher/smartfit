import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import '../../domain/services/alarm_service.dart';

/// Reproduce tres pitidos (generados en código, no hace falta ningún archivo de audio)
/// y/o vibra al terminar el descanso.
class AudioAlarmService implements AlarmService {
  final AudioPlayer _player = AudioPlayer();
  late final Uint8List _wav = _buildBeepWav();

  @override
  Future<void> ring({required bool sound, required bool vibrate}) async {
    if (sound) {
      try {
        await _player.stop();
        await _player.play(BytesSource(_wav));
      } catch (_) {
        await SystemSound.play(SystemSoundType.alert); // respaldo si falla el audio
      }
    }
    if (vibrate) {
      for (var i = 0; i < 3; i++) {
        await HapticFeedback.heavyImpact();
        await Future.delayed(const Duration(milliseconds: 300));
      }
    }
  }

  Uint8List _buildBeepWav() {
    const rate = 22050;
    final samples = <int>[];
    void tone(double seconds, double hz) {
      final n = (seconds * rate).round();
      for (var i = 0; i < n; i++) {
        final env = (min(i, n - i) / (rate * 0.01)).clamp(0.0, 1.0).toDouble();
        samples.add((sin(2 * pi * hz * i / rate) * env * 0.7 * 32767).round());
      }
    }

    void silence(double seconds) =>
        samples.addAll(List.filled((seconds * rate).round(), 0));

    for (var k = 0; k < 3; k++) {
      tone(0.2, 880);
      silence(0.15);
    }

    final bytes = ByteData(44 + samples.length * 2);
    void text(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        bytes.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    text(0, 'RIFF');
    bytes.setUint32(4, 36 + samples.length * 2, Endian.little);
    text(8, 'WAVE');
    text(12, 'fmt ');
    bytes.setUint32(16, 16, Endian.little);
    bytes.setUint16(20, 1, Endian.little); // PCM
    bytes.setUint16(22, 1, Endian.little); // mono
    bytes.setUint32(24, rate, Endian.little);
    bytes.setUint32(28, rate * 2, Endian.little);
    bytes.setUint16(32, 2, Endian.little);
    bytes.setUint16(34, 16, Endian.little);
    text(36, 'data');
    bytes.setUint32(40, samples.length * 2, Endian.little);
    for (var i = 0; i < samples.length; i++) {
      bytes.setInt16(44 + i * 2, samples[i], Endian.little);
    }
    return bytes.buffer.asUint8List();
  }
}
