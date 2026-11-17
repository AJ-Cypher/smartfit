import 'package:material_ui/material_ui.dart';
import 'data/app_database.dart';
import 'routine_screen.dart';

void main() => runApp(const SmartFitApp());

class SmartFitApp extends StatelessWidget {
  const SmartFitApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SmartFit',
        theme: ThemeData(
            colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
        home: const HomeShell(),
      );
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  // Al cambiar de pestaña se vuelve a crear la pantalla y recarga los datos.
  @override
  Widget build(BuildContext context) => Scaffold(
        body: _index == 0 ? const TodayScreen() : const RoutineScreen(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.fitness_center), label: 'Hoy'),
            NavigationDestination(
                icon: Icon(Icons.edit_calendar), label: 'Rutina'),
          ],
        ),
      );
}

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});
  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final _db = AppDatabase.instance;
  Map<String, Object?>? _day;
  List<Map<String, Object?>> _exercises = [];
  Map<String, Map<String, Object?>> _logged = {};
  int? _sessionId;
  int _weekday = DateTime.now().weekday; // 1=lunes ... 7=domingo

  String get _today => DateTime.now().toIso8601String().substring(0, 10);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final day = await _db.dayForWeekday(_weekday);
    if (day == null) {
      setState(() => _day = null);
      return;
    }
    final dayId = day['id'] as int;
    final session = await _db.sessionFor(dayId, _today);
    final ex = await _db.dayExercises(dayId);
    final logged = await _db.loggedSets(session);
    setState(() {
      _day = day;
      _sessionId = session;
      _exercises = ex;
      _logged = logged;
    });
  }

  Widget _dayPicker() => PopupMenuButton<int>(
        icon: const Icon(Icons.calendar_month),
        tooltip: 'Ver otro día',
        onSelected: (d) {
          _weekday = d;
          _load();
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 1, child: Text('Lunes')),
          PopupMenuItem(value: 2, child: Text('Martes')),
          PopupMenuItem(value: 3, child: Text('Miércoles')),
          PopupMenuItem(value: 4, child: Text('Jueves')),
          PopupMenuItem(value: 5, child: Text('Viernes')),
          PopupMenuItem(value: 6, child: Text('Sábado')),
          PopupMenuItem(value: 7, child: Text('Domingo')),
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (_day == null) {
      return Scaffold(
          appBar: AppBar(title: const Text('SmartFit'), actions: [_dayPicker()]),
          body: const Center(child: Text('Hoy es día de descanso 💤')));
    }
    return Scaffold(
      appBar: AppBar(title: Text(_day!['name'] as String), actions: [_dayPicker()]),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (final ex in _exercises)
            ExerciseCard(
              exercise: ex,
              sessionId: _sessionId!,
              logged: _logged,
              onChanged: _load,
            ),
        ],
      ),
    );
  }
}

class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.sessionId,
    required this.logged,
    required this.onChanged,
  });
  final Map<String, Object?> exercise;
  final int sessionId;
  final Map<String, Map<String, Object?>> logged;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final exId = exercise['exercise_id'] as int;
    final sets = exercise['sets'] as int;
    final repsMin = exercise['reps_min'] as int;
    final repsMax = exercise['reps_max'] as int;
    final target = (exercise['target_weight_lbs'] as num).toDouble();
    final reps = repsMin == repsMax ? '$repsMin' : '$repsMin-$repsMax';
    final notes = (exercise['notes'] as String?) ?? '';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(exercise['name'] as String,
              style: Theme.of(context).textTheme.titleMedium),
          Text('${exercise['muscle_group'] ?? ''} · $sets x $reps · '
              '${target.toStringAsFixed(target % 1 == 0 ? 0 : 1)} lbs'
              '${notes.isEmpty ? '' : ' · $notes'}'),
          const SizedBox(height: 8),
          for (var s = 1; s <= sets; s++)
            SetRow(
              key: ValueKey('$exId-$s-${logged['$exId-$s']?['reps']}'),
              setNumber: s,
              initialReps: (logged['$exId-$s']?['reps'] as int?) ?? repsMax,
              initialWeight:
                  (logged['$exId-$s']?['weight_lbs'] as num?)?.toDouble() ??
                      target,
              done: logged.containsKey('$exId-$s'),
              onSave: (r, w) async {
                await AppDatabase.instance.saveSet(sessionId, exId, s, r, w);
                onChanged();
              },
              onUndo: () async {
                await AppDatabase.instance.deleteSet(sessionId, exId, s);
                onChanged();
              },
            ),
        ]),
      ),
    );
  }
}

class SetRow extends StatefulWidget {
  const SetRow({
    super.key,
    required this.setNumber,
    required this.initialReps,
    required this.initialWeight,
    required this.done,
    required this.onSave,
    required this.onUndo,
  });
  final int setNumber, initialReps;
  final double initialWeight;
  final bool done;
  final Future<void> Function(int reps, double weight) onSave;
  final Future<void> Function() onUndo;

  @override
  State<SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<SetRow> {
  late int reps = widget.initialReps;
  late double weight = widget.initialWeight;

  Widget _stepper(String label, String value, VoidCallback minus,
          VoidCallback plus) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: widget.done ? null : minus,
            icon: const Icon(Icons.remove_circle_outline)),
        SizedBox(
            width: 64,
            child: Text('$value $label', textAlign: TextAlign.center)),
        IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: widget.done ? null : plus,
            icon: const Icon(Icons.add_circle_outline)),
      ]);

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      SizedBox(width: 28, child: Text('${widget.setNumber}')),
      _stepper('reps', '$reps', () => setState(() => reps = reps > 1 ? reps - 1 : 1),
          () => setState(() => reps++)),
      _stepper('lb', weight.toStringAsFixed(weight % 1 == 0 ? 0 : 1),
          () => setState(() => weight = weight >= 5 ? weight - 5 : 0),
          () => setState(() => weight += 5)),
      const Spacer(),
      IconButton(
        icon: Icon(widget.done ? Icons.check_circle : Icons.circle_outlined,
            color: widget.done ? Colors.green : null),
        onPressed: () => widget.done ? widget.onUndo() : widget.onSave(reps, weight),
      ),
    ]);
  }
}