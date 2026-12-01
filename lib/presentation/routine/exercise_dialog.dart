import 'package:material_ui/material_ui.dart';
import '../../core/format.dart';
import '../../domain/entities/entities.dart';
import '../../domain/entities/muscle_groups.dart';

/// Formulario para crear o editar un ejercicio (nombre, grupo, series, reps, peso, notas).
class ExerciseDialog extends StatefulWidget {
  const ExerciseDialog({super.key, this.existing});
  final RoutineExercise? existing;

  @override
  State<ExerciseDialog> createState() => _ExerciseDialogState();
}

class _ExerciseDialogState extends State<ExerciseDialog> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final String _originalGroup = widget.existing?.muscleGroup ?? '';
  late String _muscleGroup = _originalGroup;
  late final _sets = TextEditingController(text: '${widget.existing?.sets ?? 3}');
  late final _repsMin = TextEditingController(text: '${widget.existing?.repsMin ?? 8}');
  late final _repsMax = TextEditingController(text: '${widget.existing?.repsMax ?? 10}');
  late final _weight = TextEditingController(
      text: fmtWeight(widget.existing?.targetWeightLbs ?? 0));
  late final _notes = TextEditingController(text: widget.existing?.notes);

  @override
  void dispose() {
    for (final c in [_name, _sets, _repsMin, _repsMax, _weight, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _number(TextEditingController c, String label) => Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: TextField(
            controller: c,
            decoration: InputDecoration(labelText: label),
            keyboardType: TextInputType.number,
          ),
        ),
      );
      
  List<String> get _muscleGroupOptions => [
    ...muscleGroups,
    if(_originalGroup.isNotEmpty && !muscleGroups.contains(_originalGroup))
      _originalGroup,

  ];

  Widget _buildMuscleGroupDropdown() => DropdownButtonFormField<String>(
    initialValue: _muscleGroup.isEmpty ? null : _muscleGroup,
    decoration: const InputDecoration(labelText: 'Grupo muscular'),
    isExpanded: true,
    menuMaxHeight: 320,
    items: [
      for (final g in _muscleGroupOptions)
        DropdownMenuItem(value: g, child: Text(g)),
    ],
    onChanged: (value) => _muscleGroup = value ?? '',
  ); 
    
  

  void _save() {
    if (_name.text.trim().isEmpty) return;
    final lo = int.tryParse(_repsMin.text) ?? 8;
    Navigator.pop(
      context,
      ExerciseInput(
        name: _name.text,
        muscleGroup: _muscleGroup,
        sets: int.tryParse(_sets.text) ?? 3,
        repsMin: lo,
        repsMax: int.tryParse(_repsMax.text) ?? lo,
        weightLbs: double.tryParse(_weight.text.replaceAll(',', '.')) ?? 0,
        notes: _notes.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Nuevo ejercicio' : 'Editar ejercicio'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Ejercicio')),
          _buildMuscleGroupDropdown(),
          Row(children: [
            _number(_sets, 'Series'),
            _number(_repsMin, 'Reps mín'),
            _number(_repsMax, 'Reps máx'),
          ]),
          TextField(
            controller: _weight,
            decoration: const InputDecoration(labelText: 'Peso objetivo (lbs)'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          TextField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Observaciones')),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}
