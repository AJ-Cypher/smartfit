import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../domain/entities/entities.dart';
import '../../injection.dart';
import '../settings/settings_controller.dart';
import '../timer/rest_timer_controller.dart';
import 'today_controller.dart';
import 'rest_duration_dialog.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({
    super.key,
    required this.deps,
    required this.settings,
    required this.timer,
  });
  final AppDependencies deps;
  final SettingsController settings;
  final RestTimerController timer;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  late final TodayController _c = TodayController(widget.deps)..load();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        if (_c.loading && _c.day == null && _c.trainingDays.isEmpty) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final day = _c.day;
        final text = Theme.of(context).textTheme;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        weekdayName(_c.weekday),
                        style: text.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        day?.name ?? 'Día de descanso',
                        style: text.titleMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _WeekStrip(controller: _c),
                const SizedBox(height: 12),
                if (day == null)
                  const _RestCard()
                else ...[
                  _ProgressCard(done: _c.doneSets, total: _c.totalSets),
                  const SizedBox(height: 4),
                  for (final ex in day.exercises)
                    _ExerciseCard(
                      exercise: ex,
                      logged: _c.logged,
                      controller: _c,
                      settings: widget.settings,
                      timer: widget.timer,
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Fila con los 7 días: el seleccionado va relleno y un punto marca los días con sesión.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.controller});
  final TodayController controller;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final today = DateTime.now().weekday;
    return Row(
      children: [
        for (var w = 1; w <= 7; w++)
          Expanded(
            child: GestureDetector(
              onTap: () => controller.selectWeekday(w),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: w == controller.weekday
                      ? cs.primary
                      : cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                  border: w == today && w != controller.weekday
                      ? Border.all(color: cs.primary, width: 1.5)
                      : null,
                ),
                child: Column(
                  children: [
                    Text(
                      weekdayShort(w).substring(0, 3),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: w == controller.weekday
                            ? cs.onPrimary
                            : cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: controller.trainingDays.contains(w)
                            ? (w == controller.weekday
                                  ? cs.onPrimary
                                  : cs.primary)
                            : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.done, required this.total});
  final int done, total;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final value = total == 0 ? 0.0 : done / total;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [cs.primary, cs.tertiary]),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            done == total && total > 0
                ? '¡Entrenamiento completo! 💪'
                : 'Progreso de hoy',
            style: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            '$done / $total series',
            style: TextStyle(
              color: cs.onPrimary,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              backgroundColor: cs.onPrimary.withValues(alpha: 0.25),
              valueColor: AlwaysStoppedAnimation(cs.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _RestCard extends StatelessWidget {
  const _RestCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Icon(Icons.bedtime_outlined, size: 48, color: cs.primary),
          const SizedBox(height: 12),
          Text(
            'Día de descanso',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          const Text(
            'Recupérate. Puedes asignarle una sesión desde la pestaña Rutina.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.logged,
    required this.controller,
    required this.settings,
    required this.timer,
  });
  final RoutineExercise exercise;
  final Map<String, LoggedSet> logged;
  final TodayController controller;
  final SettingsController settings;
  final RestTimerController timer;

  @override
  Widget build(BuildContext context) {
    final ex = exercise;
    final cs = Theme.of(context).colorScheme;
    final doneCount = List.generate(
      ex.sets,
      (index) => logged.containsKey('${ex.exerciseId}-${index + 1}'),
    ).where((done) => done).length;
    final allDone = ex.sets > 0 && doneCount == ex.sets;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: allDone ? 0.5 : 1,
      child: IgnorePointer(
        ignoring: allDone,
        child: Card(
          elevation: 0,
          color: cs.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(color: allDone ? Colors.green : cs.outlineVariant),
          ),
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ex.name,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (allDone)
                                _Pill(
                                  'Completado ✓',
                                  Colors.green.withValues(alpha: 0.2),
                                  Colors.green,
                                ),
                              if (ex.muscleGroup.isNotEmpty)
                                _Pill(
                                  ex.muscleGroup,
                                  cs.secondaryContainer,
                                  cs.onSecondaryContainer,
                                ),
                              _Pill(
                                '${ex.sets} × ${ex.repsLabel}',
                                cs.surfaceContainerHighest,
                                cs.onSurface,
                              ),
                              _Pill(
                                '${fmtWeight(ex.targetWeightLbs)} lb',
                                cs.surfaceContainerHighest,
                                cs.onSurface,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    allDone
                        ? const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 36,
                          )
                        : SizedBox(
                            width: 44,
                            height: 44,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: ex.sets == 0 ? 0 : doneCount / ex.sets,
                                  strokeWidth: 4,
                                  backgroundColor: cs.surfaceContainerHighest,
                                ),
                                Text(
                                  '$doneCount/${ex.sets}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ],
                ),
                if (ex.notes.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    ex.notes,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
                const SizedBox(height: 10),
                for (var s = 1; s <= ex.sets; s++)
                  _SetTile(
                    key: ValueKey(
                      '${ex.exerciseId}-$s-${logged['${ex.exerciseId}-$s']?.reps}',
                    ),
                    setNumber: s,
                    initialReps:
                        logged['${ex.exerciseId}-$s']?.reps ?? ex.repsMax,
                    initialWeight:
                        logged['${ex.exerciseId}-$s']?.weightLbs ??
                        ex.targetWeightLbs,
                    done: logged.containsKey('${ex.exerciseId}-$s'),
                    lastWeek: controller.lastWeek[ex.exerciseId]?.setNumber(s),
                    onSave: (reps, weight) async {
                      await controller.save(ex.exerciseId, s, reps, weight);
                      if (!context.mounted || !settings.settings.autoStartTimer)
                        return;
                      final seconds = await showRestDurationDialog(
                        context,
                        initialSeconds: settings.settings.restSeconds,
                      );
                      if (seconds != null) timer.start(seconds);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Anterior · 14 nov: 90 lb × 8" para la misma serie de la última vez.

int _compareToLastWeek(int reps, double weight, LoggedSet lastWeek) {
  final byWeight = weight.compareTo(lastWeek.weightLbs);
  return byWeight != 0 ? byWeight : reps.compareTo(lastWeek.reps);
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, this.background, this.foreground);
  final String label;
  final Color background, foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: foreground,
      ),
    ),
  );
}

class _SetTile extends StatefulWidget {
  const _SetTile({
    super.key,
    required this.setNumber,
    required this.initialReps,
    required this.initialWeight,
    required this.done,
    required this.lastWeek,
    required this.onSave,
  });
  final int setNumber, initialReps;
  final double initialWeight;
  final bool done;
  final LoggedSet? lastWeek;
  final Future<void> Function(int reps, double weight) onSave;

  @override
  State<_SetTile> createState() => _SetTileState();
}

class _SetTileState extends State<_SetTile> {
  late int reps = widget.initialReps;
  late double weight = widget.initialWeight;
  bool _tapped = false;
  bool get _isDone => widget.done || _tapped;

  Widget _stepper(
    String value,
    String unit,
    VoidCallback minus,
    VoidCallback plus,
  ) {
    final style = IconButton.styleFrom(
      minimumSize: const Size(30, 30),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton.filledTonal(
            style: style,
            iconSize: 18,
            onPressed: _isDone ? null : minus,
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 52,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(unit, style: const TextStyle(fontSize: 10)),
              ],
            ),
          ),
          IconButton.filledTonal(
            style: style,
            iconSize: 18,
            onPressed: _isDone ? null : plus,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

    Widget _buildLastWeekRow(ColorScheme colors) {
    final last = widget.lastWeek;
    final label = last == null
        ? 'Semana pasada: sin registro'
        : 'Semana pasada: ${last.reps} reps × ${fmtWeight(last.weightLbs)} lb';
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 6),
      child: Row(children: [
        Icon(Icons.history, size: 14, color: colors.onSurfaceVariant),
        const SizedBox(width: 4),
        Expanded(
          child: Text(label,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
        ),
        if (last != null) _buildTrendIcon(last, colors),
      ]),
    );
  }

  Widget _buildTrendIcon(LoggedSet last, ColorScheme colors) {
    final (IconData icon, Color color) = switch (_compareToLastWeek(reps, weight, last)) {
      1 => (Icons.arrow_upward, Colors.green),
      -1 => (Icons.arrow_downward, colors.error),
      _ => (Icons.drag_handle, colors.onSurfaceVariant),
    };
    return Icon(icon, size: 16, color: color);
  }
  
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: _isDone
            ? Colors.green.withValues(alpha: 0.18)
            : cs.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: _isDone ? Colors.green : cs.primary,
                foregroundColor: Colors.white,
                child: Text(
                  '${widget.setNumber}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _stepper(
                '$reps',
                'reps',
                () => setState(() => reps = reps > 1 ? reps - 1 : 1),
                () => setState(() => reps++),
              ),
              _stepper(
                fmtWeight(weight),
                'lb',
                () => setState(() => weight = weight >= 5 ? weight - 5 : 0),
                () => setState(() => weight += 5),
              ),
              _DoneButton(
                done: _isDone,
                onPressed: () {
                  setState(() => _tapped = true);
                  widget.onSave(reps, weight);
                },
              ),
            ],
          ),
          _buildLastWeekRow(cs),
        ],
      ),
    );
  }
}



class _DoneButton extends StatelessWidget {
  const _DoneButton({required this.done, required this.onPressed});
  final bool done;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: done ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(microseconds: 350),
        curve: Curves.easeInOut,
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? Colors.green : cs.primary,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, anim) =>
              ScaleTransition(scale: anim, child: child),
          child: Icon(
            done ? Icons.check : Icons.check_outlined,
            key: ValueKey(done),
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
