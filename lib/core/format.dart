const weekdayNames = [
  'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'
];

/// weekday: 1 = lunes ... 7 = domingo (igual que DateTime.weekday)
String weekdayName(int weekday) => weekdayNames[weekday - 1];

String fmtWeight(num w) => w.toStringAsFixed(w % 1 == 0 ? 0 : 1);

const weekdayShortNames = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
String weekdayShort(int weekday) => weekdayShortNames[weekday - 1];

const monthShortNames = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
];

/// 14 nov
String fmtDay(DateTime d) => '${d.day} ${monthShortNames[d.month - 1]}';

/// 9 – 15 nov  /  28 oct – 3 nov
String fmtWeekRange(DateTime monday) {
  final sunday = DateTime(monday.year, monday.month, monday.day + 6);
  return monday.month == sunday.month
      ? '${monday.day} – ${fmtDay(sunday)}'
      : '${fmtDay(monday)} – ${fmtDay(sunday)}';
}

/// 1:30
String fmtClock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

DateTime mondayOf(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));
