import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../domain/entities/entities.dart';
import '../../injection.dart';
import 'name_dialog.dart';
import 'routine_controller.dart';
import 'session_detail_page.dart';
import 'mucle_group_icons.dart';

/// Semana completa en cuadrícula: los 7 días, con sesiones y descansos.
/// Mantén presionada una sesión y arrástrala a otro día para moverla.
class RoutinePage extends StatefulWidget {
  const RoutinePage({super.key, required this.deps});
  final AppDependencies deps;

  @override
  State<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends State<RoutinePage> {
  late final RoutineController _c = RoutineController(widget.deps)..load();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _open(int dayId) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => SessionDetailPage(controller: _c, dayId: dayId),
    ),
  );

  Future<void> _createOn(int weekday) async {
    final name = await askName(
      context,
      title: 'Nueva sesión · ${weekdayName(weekday)}',
    );
    if (name == null) return;
    final id = await _c.createDay(weekday, name);
    if (mounted) _open(id);
  }

  Widget _slot(int weekday) {
    final day = _c.dayFor(weekday);
    return DragTarget<RoutineDay>(
      onWillAcceptWithDetails: (d) => d.data.weekday != weekday,
      onAcceptWithDetails: (d) => _c.moveDay(d.data.id, weekday),
      builder: (context, candidate, _) {
        final tile = _DayCell(
          weekday: weekday,
          day: day,
          highlighted: candidate.isNotEmpty,
          onTap: () => day == null ? _createOn(weekday) : _open(day.id),
        );
        if (day == null) return tile;
        return LongPressDraggable<RoutineDay>(
          data: day,
          feedback: Material(
            color: Colors.transparent,
            child: SizedBox(
              width: 170,
              height: 140,
              child: _DayCell(weekday: weekday, day: day, onTap: () {}),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: tile),
          child: tile,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Mi semana')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Toca un día para editarlo. Mantén presionada una sesión y '
              'arrástrala a otro día para moverla. En un día de descanso, tócalo '
              'para crear una sesión.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [for (var w = 1; w <= 7; w++) _slot(w)],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.weekday,
    required this.day,
    required this.onTap,
    this.highlighted = false,
  });

  final int weekday;
  final RoutineDay? day;
  final VoidCallback onTap;
  final bool highlighted;

  IconData _iconFor(RoutineDay? day) => day == null
      ? Icons.bedtime_outlined
      : iconForMuscleGroup(day.dominantMuscleGroup);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final d = day;
    final totalSets = d?.exercises.fold<int>(0, (a, e) => a + e.sets) ?? 0;

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: d == null ? cs.surfaceContainerHigh : cs.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: highlighted
            ? BorderSide(color: cs.primary, width: 3)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: d == null ? cs.surfaceContainerHighest : cs.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(weekdayShort(weekday),
                    style: text.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: d == null ? cs.onSurfaceVariant : cs.onPrimary)),
              ),
              const Spacer(),
              Icon(_iconFor(d),
                  color: d == null ? cs.onSurfaceVariant : cs.onPrimaryContainer),
            ]),
            const Spacer(),
            if (d == null) ...[
              Text('Descanso', style: text.titleMedium),
              Text('Toca para crear sesión', style: text.bodySmall),
            ] else ...[
              Text(d.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold, color: cs.onPrimaryContainer)),
              const SizedBox(height: 2),
              Text('${d.exercises.length} ejercicios · $totalSets series',
                  style: text.bodySmall?.copyWith(color: cs.onPrimaryContainer)),
            ],
          ]),
        ),
      ),
    );
  }
}
