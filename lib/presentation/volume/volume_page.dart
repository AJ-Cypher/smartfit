import 'package:material_ui/material_ui.dart';
import '../../core/format.dart';
import '../../domain/entities/entities.dart';
import '../../injection.dart';

/// Series semanales por grupo muscular. Toca un grupo para ver sus ejercicios,
/// las series de cada uno y los días en que se hacen.
class VolumePage extends StatefulWidget {
  const VolumePage({super.key, required this.deps});
  final AppDependencies deps;

  @override
  State<VolumePage> createState() => _VolumePageState();
}

class _VolumePageState extends State<VolumePage> {
  late final Future<List<MuscleVolume>> _future = widget.deps.getWeeklyVolume();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Series por semana')),
      body: FutureBuilder<List<MuscleVolume>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snap.data!;
          if (data.isEmpty) {
            return const Center(child: Text('Todavía no hay ejercicios en tu rutina.'));
          }
          final total = data.fold<int>(0, (a, v) => a + v.weeklySets);
          final max = data.first.weeklySets;
          return ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [cs.primary, cs.tertiary]),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Volumen semanal',
                    style: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('$total series',
                    style: TextStyle(
                        color: cs.onPrimary, fontSize: 30, fontWeight: FontWeight.bold)),
                Text('${data.length} grupos musculares · según las series planificadas en tu rutina',
                    style: TextStyle(color: cs.onPrimary)),
              ]),
            ),
            const SizedBox(height: 12),
            for (final v in data) _GroupCard(volume: v, max: max),
          ]);
        },
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.volume, required this.max});
  final MuscleVolume volume;
  final int max;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final v = volume;
    return Card(
      elevation: 0,
      color: cs.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: cs.outlineVariant)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          title: Row(children: [
            Expanded(
                child: Text(v.muscleGroup,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold))),
            Text('${v.weeklySets} series',
                style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
          ]),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                    value: v.weeklySets / max, minHeight: 8),
              ),
              const SizedBox(height: 6),
              Text('${v.exercises.length} ${v.exercises.length == 1 ? 'ejercicio' : 'ejercicios'}'
                  ' · ${v.daysPerWeek} ${v.daysPerWeek == 1 ? 'día' : 'días'} por semana'),
            ]),
          ),
          children: [
            for (final e in v.exercises)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                        child: Text(e.name,
                            style: const TextStyle(fontWeight: FontWeight.w600))),
                    Text('${e.sets} series',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 4, children: [
                    for (final d in e.days)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: cs.secondaryContainer,
                            borderRadius: BorderRadius.circular(20)),
                        child: Text('${weekdayShort(d.weekday)} · ${d.sets}',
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
