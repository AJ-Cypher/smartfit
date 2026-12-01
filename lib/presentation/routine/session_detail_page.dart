import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../domain/entities/entities.dart';
import 'exercise_dialog.dart';
import 'name_dialog.dart';
import 'routine_controller.dart';

/// Detalle de una sesión: aquí se editan sus ejercicios, series y repeticiones.
class SessionDetailPage extends StatelessWidget {
  const SessionDetailPage({
    super.key,
    required this.controller,
    required this.dayId,
  });
  final RoutineController controller;
  final int dayId;

  Future<void> _add(BuildContext context) async {
    final input = await showDialog<ExerciseInput>(
      context: context,
      builder: (_) => const ExerciseDialog(),
    );
    if (input != null) await controller.addExercise(dayId, input);
  }

    Widget _buildSummary(RoutineDay day, int totalSets) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(spacing: 8, children: [
            Chip(
                avatar: const Icon(Icons.calendar_today, size: 16),
                label: Text(weekdayName(day.weekday))),
            Chip(label: Text('${day.exercises.length} ejercicios')),
            Chip(label: Text('$totalSets series')),
          ]),
          const SizedBox(height: 8),
          if (day.exercises.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Esta sesión no tiene ejercicios todavía.')),
            ),
        ],
      );

  Widget _buildExerciseCard(
      BuildContext context, RoutineExercise exercise, int index) {
    final colors = Theme.of(context).colorScheme;
    final group = exercise.muscleGroup.isEmpty ? 'Sin grupo' : exercise.muscleGroup;
    return Card(
      key: ValueKey(exercise.id),
      elevation: 0,
      color: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        title: Text(exercise.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('$group · ${exercise.sets} x ${exercise.repsLabel}'
            ' · ${fmtWeight(exercise.targetWeightLbs)} lbs'),
        onTap: () => _edit(context, exercise),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, exercise)),
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
                padding: EdgeInsets.all(12), child: Icon(Icons.drag_handle)),
          ),
        ]),
      ),
    );
  }

  Future<void> _edit(BuildContext context, RoutineExercise ex) async {
    final input = await showDialog<ExerciseInput>(
      context: context,
      builder: (_) => ExerciseDialog(existing: ex),
    );
    if (input != null) await controller.updateExercise(ex.id, input);
  }

  Future<void> _delete(BuildContext context, RoutineExercise ex) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitar ejercicio'),
        content: Text(
          '¿Quitar "${ex.name}" de esta sesión? '
          'Tu historial de entrenamientos no se borra.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Quitar'),
          ),
        ],
      ),
    );
    if (ok == true) await controller.deleteExercise(ex.id);
  }

  Future<void> _rename(BuildContext context, RoutineDay day) async {
    final name = await askName(
      context,
      title: 'Renombrar sesión',
      initial: day.name,
    );
    if (name != null) await controller.renameDay(day.id, name);
  }

  Future<void> _deleteDay(BuildContext context, RoutineDay day) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar sesión'),
        content: Text(
          'Se eliminará "${day.name}" y sus ejercicios, y ${weekdayName(day.weekday)} '
          'pasará a ser día de descanso. Lo que ya registraste se conserva.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await controller.deleteDay(day.id);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        RoutineDay? day;
        for (final d in controller.days) {
          if (d.id == dayId) day = d;
        }
        if (day == null) return const Scaffold(); // sesión eliminada
        final current = day;
        final totalSets = current.exercises.fold<int>(0, (a, e) => a + e.sets);

        return Scaffold(
          appBar: AppBar(
            title: Text(current.name),
            actions: [
              PopupMenuButton<String>(
                onSelected: (v) => v == 'rename'
                    ? _rename(context, current)
                    : _deleteDay(context, current),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'rename',
                    child: Text('Renombrar sesión'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Eliminar sesión'),
                  ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _add(context),
            icon: const Icon(Icons.add),
            label: const Text('Ejercicio'),
          ),
          body: ReorderableListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            buildDefaultDragHandles: false,
            header: _buildSummary(current, totalSets),
            onReorder: (oldIndex, newIndex) =>
                controller.reorderExercises(current.id, oldIndex, newIndex),
            children: [
              for (final (index, exercise) in current.exercises.indexed)
                _buildExerciseCard(context, exercise, index),
            ],
          ),
        );
      },
    );
  }
}
