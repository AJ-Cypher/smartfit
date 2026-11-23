import 'package:material_ui/material_ui.dart';
import '../../core/format.dart';
import '../../domain/entities/entities.dart';
import '../../injection.dart';
import 'history_controller.dart';

/// Historial por semana (empieza en la semana pasada) con el progreso de fuerza.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.deps});
  final AppDependencies deps;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final HistoryController _c = HistoryController(widget.deps)..load();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        final report = _c.report;
        return Scaffold(
          appBar: AppBar(title: const Text('Historial')),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh, borderRadius: BorderRadius.circular(24)),
              child: Row(children: [
                IconButton(
                    icon: const Icon(Icons.chevron_left), onPressed: () => _c.shiftWeek(-1)),
                Expanded(
                  child: Column(children: [
                    Text(_c.weekLabel,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(fmtWeekRange(_c.weekStart)),
                  ]),
                ),
                IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _c.canGoForward ? () => _c.shiftWeek(1) : null),
              ]),
            ),
            const SizedBox(height: 16),
            if (_c.loading && report == null)
              const Center(child: CircularProgressIndicator())
            else if (report == null || report.sessions.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                    color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(24)),
                child: const Text(
                    'No hay entrenamientos registrados en esta semana. '
                    'Marca tus series en la pestaña Hoy y aparecerán aquí.',
                    textAlign: TextAlign.center),
              )
            else ...[
              Text('Progreso de fuerza', style: Theme.of(context).textTheme.titleMedium),
              Text('Comparado con la semana anterior',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              for (final p in report.progress) _ProgressTile(progress: p),
              const SizedBox(height: 16),
              Text('Entrenamientos', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final s in report.sessions) _SessionTile(session: s),
            ],
          ]),
        );
      },
    );
  }
}

class _ProgressTile extends StatelessWidget {
  const _ProgressTile({required this.progress});
  final ExerciseProgress progress;

  String _signed(double v) => '${v > 0 ? '+' : v < 0 ? '−' : ''}${fmtWeight(v.abs())}';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = progress;
    final delta = p.topWeightDelta;
    final Color color;
    final IconData icon;
    final String label;
    if (delta == null) {
      color = cs.primary;
      icon = Icons.fiber_new;
      label = 'Nuevo';
    } else if (delta > 0) {
      color = Colors.green;
      icon = Icons.arrow_upward;
      label = '${_signed(delta)} lb';
    } else if (delta < 0) {
      color = cs.error;
      icon = Icons.arrow_downward;
      label = '${_signed(delta)} lb';
    } else {
      color = cs.onSurfaceVariant;
      icon = Icons.drag_handle;
      label = 'Igual';
    }
    final vd = p.volumeDelta;
    return Card(
      elevation: 0,
      color: cs.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: cs.outlineVariant)),
      child: ListTile(
        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('Mejor serie: ${fmtWeight(p.topWeight)} lb · '
            'Volumen: ${p.volume.round()} lb'
            '${vd == null ? '' : ' (${vd >= 0 ? '+' : '−'}${vd.abs().round()})'}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ]),
        ),
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});
  final HistorySession session;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = session;
    return Card(
      elevation: 0,
      color: cs.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(s.dayName, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${weekdayName(s.date.weekday)} ${fmtDay(s.date)} · '
              '${s.exercises.length} ejercicios'),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final e in s.exercises)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Wrap(spacing: 6, runSpacing: 4, children: [
                    for (final set in e.sets)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: cs.secondaryContainer,
                            borderRadius: BorderRadius.circular(20)),
                        child: Text('S${set.setNumber} · ${fmtWeight(set.weightLbs)} × ${set.reps}',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: cs.onSecondaryContainer)),
                      ),
                  ]),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}
