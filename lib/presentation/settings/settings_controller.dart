import 'package:flutter/foundation.dart';
import '../../domain/entities/entities.dart';
import '../../injection.dart';

/// Ajustes de la app. Se carga al abrir y cada cambio se guarda al instante.
class SettingsController extends ChangeNotifier {
  SettingsController(this._d);
  final AppDependencies _d;

  AppSettings settings = const AppSettings();

  Future<void> load() async {
    settings = await _d.getSettings();
    notifyListeners();
  }

  Future<void> update(AppSettings next) async {
    settings = next;
    notifyListeners();
    await _d.saveSettings(next);
  }
}
