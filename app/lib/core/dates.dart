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

/// `avril`, or `25 avril au 24 mai` when months start on another day.
String formatMonth(Period month, {required Day today}) {
  final Period(:start, :end) = month;
  if (start.day != 1) return formatRange(month, today: today);
  final year = end.year == today.year ? '' : ' ${end.year}';
  return '${monthName(start.month)}$year';
}

/// `5 au 11 avril`: the month is only given twice when it changes.
String formatRange(Period range, {required Day today}) {
  final Period(:start, :end) = range;
  final to = formatDate(end, today: today);
  if (start == end) return to;
  final from = start.month == end.month && start.year == end.year
      ? (start.day == 1 ? '1er' : '${start.day}')
      : start.year == end.year
      ? formatDate(start, today: start)
      : formatDate(start, today: today);
  return '$from au $to';
}
