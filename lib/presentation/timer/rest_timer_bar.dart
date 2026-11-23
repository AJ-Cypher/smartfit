import 'package:material_ui/material_ui.dart';
import '../../core/format.dart';
import 'rest_timer_controller.dart';

/// Barra del temporizador: se muestra encima de la navegación en todas las pestañas.
class RestTimerBar extends StatelessWidget {
  const RestTimerBar({super.key, required this.controller});
  final RestTimerController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.state == RestTimerState.idle) return const SizedBox.shrink();
        final cs = Theme.of(context).colorScheme;
        final finished = controller.state == RestTimerState.finished;
        final remaining = controller.remainingSeconds;
        final progress = controller.totalSeconds == 0
            ? 0.0
            : (1 - remaining / controller.totalSeconds).clamp(0.0, 1.0).toDouble();

        return Container(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: finished
                    ? [Colors.green.shade700, Colors.green.shade500]
                    : [cs.primary, cs.tertiary]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(children: [
            Icon(finished ? Icons.notifications_active : Icons.timer, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(finished ? '¡Descanso terminado!' : 'Descanso',
                    style: const TextStyle(color: Colors.white, fontSize: 12)),
                Text(finished ? 'Siguiente serie 💪' : fmtClock(remaining),
                    style: const TextStyle(
                        color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                if (!finished) ...[
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                  ),
                ],
              ]),
            ),
            if (!finished) ...[
              TextButton(
                  onPressed: () => controller.adjust(-15),
                  child: const Text('-15', style: TextStyle(color: Colors.white))),
              TextButton(
                  onPressed: () => controller.adjust(15),
                  child: const Text('+15', style: TextStyle(color: Colors.white))),
            ],
            IconButton(
                onPressed: controller.stop,
                icon: Icon(finished ? Icons.close : Icons.stop_circle_outlined,
                    color: Colors.white)),
          ]),
        );
      },
    );
  }
}
