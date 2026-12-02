import 'package:material_ui/material_ui.dart';
import '../../core/format.dart';

const _presetSeconds = [30, 60, 90, 120, 180];
const _stepSeconds = 15;
const _minSeconds = 15;
const _maxSeconds = 600;

/// Pregunta cuánto durará el descanso. Devuelve null si se elige "Sin descanso".
Future<int?> showRestDurationDialog(
  BuildContext context, {
  required int initialSeconds,
}) =>
    showDialog<int>(
      context: context,
      builder: (_) => _RestDurationDialog(initialSeconds: initialSeconds),
    );

class _RestDurationDialog extends StatefulWidget {
  const _RestDurationDialog({required this.initialSeconds});
  final int initialSeconds;

  @override
  State<_RestDurationDialog> createState() => _RestDurationDialogState();
}

class _RestDurationDialogState extends State<_RestDurationDialog> {
  late int _seconds =
      widget.initialSeconds.clamp(_minSeconds, _maxSeconds).toInt();

  void _change(int deltaSeconds) => setState(() {
        _seconds = (_seconds + deltaSeconds).clamp(_minSeconds, _maxSeconds).toInt();
      });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('¿Cuánto descanso?'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        _buildClockRow(context),
        const SizedBox(height: 16),
        _buildPresets(),
      ]),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Sin descanso'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _seconds),
          child: const Text('Iniciar'),
        ),
      ],
    );
  }

  Widget _buildClockRow(BuildContext context) =>
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton.filledTonal(
          onPressed: () => _change(-_stepSeconds),
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 120,
          child: Text(
            fmtClock(_seconds),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displaySmall,
          ),
        ),
        IconButton.filledTonal(
          onPressed: () => _change(_stepSeconds),
          icon: const Icon(Icons.add),
        ),
      ]);

  Widget _buildPresets() => Wrap(spacing: 8, runSpacing: 8, children: [
        for (final preset in _presetSeconds)
          ChoiceChip(
            label: Text(fmtClock(preset)),
            selected: _seconds == preset,
            onSelected: (_) => setState(() => _seconds = preset),
          ),
      ]);
}