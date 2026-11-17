import 'package:material_ui/material_ui.dart';
import 'data/app_database.dart';

class RoutineScreen extends StatefulWidget {
  const RoutineScreen({super.key});
  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  final _db = AppDatabase.instance;
  List<Map<String, Object?>> _days = [];
  final Map<int, List<Map<String, Object?>>> _exercises = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final days = await _db.allDays();
    final ex = <int, List<Map<String, Object?>>>{};
    for (final d in days) {
      ex[d['id'] as int] = await _db.dayExercises(d['id'] as int);
    }
    setState(() {
      _days = days;
      _exercises
        ..clear()
        ..addAll(ex);
    });
  }

  String _fmtWeight(num w) => w.toStringAsFixed(w % 1 == 0 ? 0 : 1);

  Future<void> _edit(Map<String, Object?> row) async {
    final r = await showDialog<Map<String, dynamic>>(
        context: context, builder: (_) => _ExerciseDialog(existing: row));
    if (r == null) return;
    await _db.updateRoutineExercise(row['id'] as int,
        sets: r['sets'],
        repsMin: r['repsMin'],
        repsMax: r['repsMax'],
        weight: r['weight'],
        notes: r['notes']);
    _load();
  }

  Future<void> _add(int dayId) async {
    final r = await showDialog<Map<String, dynamic>>(
        context: context, builder: (_) => const _ExerciseDialog());
    if (r == null) return;
    await _db.addRoutineExercise(dayId,
        name: r['name'],
        group: r['group'],
        sets: r['sets'],
        repsMin: r['repsMin'],
        repsMax: r['repsMax'],
        weight: r['weight'],
        notes: r['notes']);
    _load();
  }

  Future<void> _delete(Map<String, Object?> row) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Quitar ejercicio'),
        content: Text('¿Quitar "${row['name']}" de este día? '
            'Tu historial de entrenamientos no se borra.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Quitar')),
        ],
      ),
    );
    if (ok != true) return;
    await _db.deleteRoutineExercise(row['id'] as int);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi rutina')),
      body: ListView(children: [
        for (final day in _days)
          ExpansionTile(
            key: PageStorageKey('day-${day['id']}'),
            title: Text(day['name'] as String),
            children: [
              for (final ex in _exercises[day['id'] as int] ?? [])
                ListTile(
                  title: Text(ex['name'] as String),
                  subtitle: Text('${ex['muscle_group'] ?? ''} · '
                      '${ex['sets']} x ${ex['reps_min'] == ex['reps_max'] ? ex['reps_min'] : '${ex['reps_min']}-${ex['reps_max']}'} · '
                      '${_fmtWeight(ex['target_weight_lbs'] as num)} lbs'),
                  onTap: () => _edit(ex),
                  trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(ex)),
                ),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Agregar ejercicio'),
                onTap: () => _add(day['id'] as int),
              ),
            ],
          ),
      ]),
    );
  }
}

class _ExerciseDialog extends StatefulWidget {
  const _ExerciseDialog({this.existing});
  final Map<String, Object?>? existing;
  @override
  State<_ExerciseDialog> createState() => _ExerciseDialogState();
}

class _ExerciseDialogState extends State<_ExerciseDialog> {
  late final name = TextEditingController();
  late final group =
      TextEditingController(text: widget.existing?['muscle_group'] as String?);
  late final sets =
      TextEditingController(text: '${widget.existing?['sets'] ?? 3}');
  late final repsMin =
      TextEditingController(text: '${widget.existing?['reps_min'] ?? 8}');
  late final repsMax =
      TextEditingController(text: '${widget.existing?['reps_max'] ?? 10}');
  late final weight = TextEditingController(
      text: '${widget.existing?['target_weight_lbs'] ?? 0}');
  late final notes =
      TextEditingController(text: widget.existing?['notes'] as String?);

  @override
  void dispose() {
    for (final c in [name, group, sets, repsMin, repsMax, weight, notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _num(TextEditingController c, String label, {bool decimal = false}) =>
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: TextField(
            controller: c,
            decoration: InputDecoration(labelText: label),
            keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          ),
        ),
      );

  void _save() {
    final isNew = widget.existing == null;
    if (isNew && name.text.trim().isEmpty) return;
    final lo = int.tryParse(repsMin.text) ?? 1;
    final hi = int.tryParse(repsMax.text) ?? lo;
    Navigator.pop(context, {
      'name': name.text.trim(),
      'group': group.text.trim(),
      'sets': int.tryParse(sets.text) ?? 3,
      'repsMin': lo <= hi ? lo : hi,
      'repsMax': lo <= hi ? hi : lo,
      'weight': double.tryParse(weight.text.replaceAll(',', '.')) ?? 0.0,
      'notes': notes.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;
    return AlertDialog(
      title: Text(isNew ? 'Nuevo ejercicio' : '${widget.existing!['name']}'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (isNew) ...[
            TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Ejercicio')),
            TextField(
                controller: group,
                decoration:
                    const InputDecoration(labelText: 'Grupo muscular')),
          ],
          Row(children: [
            _num(sets, 'Series'),
            _num(repsMin, 'Reps mín'),
            _num(repsMax, 'Reps máx'),
          ]),
          TextField(
            controller: weight,
            decoration: const InputDecoration(labelText: 'Peso objetivo (lbs)'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          TextField(
              controller: notes,
              decoration: const InputDecoration(labelText: 'Observaciones')),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar')),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}