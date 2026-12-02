import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../domain/entities/entities.dart';
import '../../injection.dart';
import 'settings_controller.dart';
import 'alarm_sound_labels.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.deps, required this.controller});
  final AppDependencies deps;
  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.settings;
        final title = Theme.of(context).textTheme.titleMedium;
        return Scaffold(
          appBar: AppBar(title: const Text('Configuración')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Apariencia', style: title),
              const SizedBox(height: 8),
              SegmentedButton<AppThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: AppThemeMode.system,
                    icon: Icon(Icons.brightness_auto),
                    label: Text('Sistema'),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.light,
                    icon: Icon(Icons.light_mode),
                    label: Text('Claro'),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.dark,
                    icon: Icon(Icons.dark_mode),
                    label: Text('Oscuro'),
                  ),
                ],
                selected: {s.themeMode},
                onSelectionChanged: (v) =>
                    controller.update(s.copyWith(themeMode: v.first)),
              ),
              const SizedBox(height: 4),
              Text(
                s.themeMode == AppThemeMode.system
                    ? 'Sigue el modo del teléfono: rojo y blanco de día, rojo y negro de noche.'
                    : s.themeMode == AppThemeMode.light
                    ? 'Siempre rojo y blanco.'
                    : 'Siempre rojo y negro.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              Text('Temporizador de descanso', style: title),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Duración'),
                  const Spacer(),
                  Text(
                    fmtClock(s.restSeconds),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Slider(
                min: 15,
                max: 300,
                divisions: 19, // pasos de 15 segundos
                value: s.restSeconds.clamp(15, 300).toDouble(),
                label: fmtClock(s.restSeconds),
                onChanged: (v) =>
                    controller.update(s.copyWith(restSeconds: v.round())),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Preguntar el descanso al completar una serie'),
                value: s.autoStartTimer,
                onChanged: (v) =>
                    controller.update(s.copyWith(autoStartTimer: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sonido al terminar'),
                value: s.soundEnabled,
                onChanged: (v) =>
                    controller.update(s.copyWith(soundEnabled: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Vibración al terminar'),
                value: s.vibrationEnabled,
                onChanged: (v) =>
                    controller.update(s.copyWith(vibrationEnabled: v)),
              ),
              const SizedBox(height: 8),
              Text('Sonido de la alarma', style: title),
              RadioGroup<AlarmSound>(
                groupValue: s.alarmSound,
                onChanged: (value) =>
                    controller.update(s.copyWith(alarmSound: value)),
                child: Column(
                  children: [
                    for (final tone in AlarmSound.values)
                      RadioListTile<AlarmSound>(
                        contentPadding: EdgeInsets.zero,
                        title: Text(tone.label),
                        value: tone,
                      ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.volume_up),
                  label: const Text('Probar aviso'),
                  onPressed: () => deps.scheduleRestAlarm(
                    DateTime.now().add(const Duration(seconds: 3)),
                    tone: s.alarmSound,
                    sound: s.soundEnabled,
                    vibrate: s.vibrationEnabled
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
