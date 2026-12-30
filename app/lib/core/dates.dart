import 'package:budget_engine/budget_engine.dart';

const _months = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

String monthName(int month) => _months[month - 1];

/// The year is only given when it is not the current one.
String formatDay(Day d, {required Day today}) {
  if (d == today) return "aujourd'hui";
  if (d == today.addDays(-1)) return 'hier';
  return formatDate(d, today: today);
}

/// Like [formatDay], without "aujourd'hui" and "hier".
String formatDate(Day d, {required Day today}) {
  final day = d.day == 1 ? '1er' : '${d.day}';
  final year = d.year == today.year ? '' : ' ${d.year}';
  return '$day ${monthName(d.month)}$year';
}
