import 'package:material_ui/material_ui.dart';

import 'domain/entities/entities.dart';
import 'injection.dart';
import 'presentation/home_shell.dart';
import 'presentation/settings/settings_controller.dart';
import 'presentation/theme/app_theme.dart';

import 'package:alarm/alarm.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Alarm.init();
  await Permission.notification.request();
  await Permission.scheduleExactAlarm.request();
  final deps = AppDependencies.create();
  final settings = SettingsController(deps);
  await settings.load(); // el tema se aplica desde el primer cuadro
  runApp(SmartFitApp(deps: deps, settings: settings));
}

class SmartFitApp extends StatelessWidget {
  const SmartFitApp({super.key, required this.deps, required this.settings});
  final AppDependencies deps;
  final SettingsController settings;

  ThemeMode _mode(AppThemeMode m) => switch (m) {
    AppThemeMode.system => ThemeMode.system, // lo toma del teléfono
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) => MaterialApp(
      title: 'SmartFit Pro',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _mode(settings.settings.themeMode),
      home: HomeShell(deps: deps, settings: settings),
    ),
  );
}
