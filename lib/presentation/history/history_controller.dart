import 'package:flutter/foundation.dart';
import '../../core/format.dart';
import '../../domain/entities/entities.dart';
import '../../injection.dart';

class HistoryController extends ChangeNotifier {
  HistoryController(this._d) {
    final thisMonday = mondayOf(DateTime.now());
    currentMonday = thisMonday;
    weekStart = DateTime(thisMonday.year, thisMonday.month, thisMonday.day - 7); // semana pasada
  }
  final AppDependencies _d;

  late final DateTime currentMonday;
  late DateTime weekStart;
  WeekReport? report;
  bool loading = true;

  bool get canGoForward => weekStart.isBefore(currentMonday);

  String get weekLabel {
    if (weekStart == currentMonday) return 'Esta semana';
    if (weekStart == DateTime(currentMonday.year, currentMonday.month, currentMonday.day - 7)) {
      return 'Semana pasada';
    }
    return 'Semana del ${fmtDay(weekStart)}';
  }

  Future<void> load() async {
    loading = true;
    notifyListeners();
    report = await _d.getWeekReport(weekStart);
    loading = false;
    notifyListeners();
  }

  void shiftWeek(int weeks) {
    weekStart = DateTime(weekStart.year, weekStart.month, weekStart.day + 7 * weeks);
    load();
  }
}
