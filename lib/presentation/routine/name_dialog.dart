import 'package:material_ui/material_ui.dart';

/// Pide un texto corto (por ejemplo el nombre de una sesión). Devuelve null si se cancela.
Future<String?> askName(BuildContext context,
    {required String title, String initial = ''}) async {
  final controller = TextEditingController(text: initial);
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Nombre de la sesión'),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Guardar')),
      ],
    ),
  );
  controller.dispose();
  final clean = result?.trim();
  return (clean == null || clean.isEmpty) ? null : clean;
}
