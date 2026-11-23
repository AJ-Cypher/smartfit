import 'package:material_ui/material_ui.dart';
import '../../domain/entities/entities.dart';
import '../../injection.dart';

/// Recuento de series semanales por grupo muscular, según la rutina actual.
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
            Card(
              child: ListTile(
                leading: const Icon(Icons.fitness_center),
                title: Text('$total series por semana'),
                subtitle: const Text('Según las series planificadas en tu rutina'),
              ),
            ),
            const SizedBox(height: 8),
            for (final v in data)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                        child: Text(v.muscleGroup,
                            style: Theme.of(context).textTheme.titleMedium)),
                    Text('${v.weeklySets} series · '
                        '${v.daysPerWeek} ${v.daysPerWeek == 1 ? 'día' : 'días'}/sem'),
                  ]),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                      value: v.weeklySets / max, minHeight: 8,
                      borderRadius: BorderRadius.circular(4)),
                ]),
              ),
          ]);
        },
      ),
    );
  }
}
