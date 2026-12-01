import 'package:material_ui/material_ui.dart';
import '../injection.dart';
import 'history/history_page.dart';
import 'routine/routine_page.dart';
import 'settings/settings_controller.dart';
import 'timer/rest_timer_bar.dart';
import 'timer/rest_timer_controller.dart';
import 'today/today_page.dart';
import 'volume/volume_page.dart';
import 'settings/settings_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.deps, required this.settings});
  final AppDependencies deps;
  final SettingsController settings;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  // El temporizador vive aquí para que siga corriendo al cambiar de pestaña.
  late final RestTimerController _timer = RestTimerController(
    onSchedule: (end) {
      final s = widget.settings.settings;
      return widget.deps.scheduleRestAlarm(end,
          tone: s.alarmSound, sound: s.soundEnabled, vibrate: s.vibrationEnabled);
    },
    onCancel: () => widget.deps.cancelRestAlarm(),
  );

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  // Al cambiar de pestaña la pantalla se vuelve a crear y recarga sus datos.
  Widget _currentPage() => switch (_index) {
    0 => TodayPage(deps: widget.deps, settings: widget.settings, timer: _timer),
    1 => RoutinePage(deps: widget.deps),
    2 => VolumePage(deps: widget.deps),
    3 => HistoryPage(deps: widget.deps),
    _ => SettingsPage(deps: widget.deps, controller: widget.settings),
    
  };

  @override
  Widget build(BuildContext context) => Scaffold(
        body: _currentPage(),
        bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
          RestTimerBar(controller: _timer),
          NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Hoy'),
              NavigationDestination(icon: Icon(Icons.edit_calendar), label: 'Rutina'),
              NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Series'),
              NavigationDestination(icon: Icon(Icons.history), label: 'Historial'),
              NavigationDestination(icon: Icon(Icons.settings), label: 'Ajustes'),
            ],
          ),
        ]),
      );
}
