/// A calendar date without time or time zone.
final class Day implements Comparable<Day> {
  factory Day(int year, int month, int day) {
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw ArgumentError('Invalid date: $year-$month-$day');
    }
    return Day._(date);
  }

  /// Reads exactly `YYYY-MM-DD`, the format of [toString].
  factory Day.parse(String iso) {
    final parts = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
    if (parts == null || iso.length != 10) {
      throw FormatException('Not a YYYY-MM-DD date', iso);
    }
    try {
      return Day(
          int.parse(parts[1]!), int.parse(parts[2]!), int.parse(parts[3]!));
    } on ArgumentError {
      throw FormatException('No such date', iso);
    }
  }

  const Day._(this._date);

  final DateTime _date;

  int get year => _date.year;
  int get month => _date.month;
  int get day => _date.day;

  /// 1 is Monday, 7 is Sunday.
  int get weekday => _date.weekday;

  bool get isLastOfMonth => day == _lastDayOf(year, month);

  Day addDays(int n) => Day._(DateTime.utc(year, month, day + n));

  /// Clamps to the last day when the target month is too short.
  Day addMonths(int n) => _clamped(year, month + n, day);

  int daysSince(Day other) => _date.difference(other._date).inDays;

  bool operator <(Day o) => compareTo(o) < 0;
  bool operator <=(Day o) => compareTo(o) <= 0;
  bool operator >(Day o) => compareTo(o) > 0;
  bool operator >=(Day o) => compareTo(o) >= 0;

  @override
  int compareTo(Day other) => _date.compareTo(other._date);

  @override
  bool operator ==(Object other) => other is Day && other._date == _date;

  @override
  int get hashCode => _date.hashCode;

  /// ISO 8601 date: `YYYY-MM-DD`.
  @override
  String toString() => _date.toIso8601String().substring(0, 10);
}

/// A range of days, both ends included.
final class Period {
  const Period(this.start, this.end);

  final Day start;
  final Day end;

  int get length => end.daysSince(start) + 1;
  bool contains(Day d) => d >= start && d <= end;
  int daysElapsed(Day today) => today.daysSince(start) + 1;
  int daysLeft(Day today) => end.daysSince(today) + 1;

  @override
  bool operator ==(Object other) =>
      other is Period && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '$start..$end';
}

/// The budget month containing [d], for months starting on [startDay] (1-31).
/// A month too short for [startDay] starts on its last day.
Period budgetMonthOf(Day d, int startDay) {
  if (startDay < 1 || startDay > 31) {
    throw ArgumentError.value(startDay, 'startDay', 'must be between 1 and 31');
  }
  final startsThisMonth = d >= _clamped(d.year, d.month, startDay);
  final month = startsThisMonth ? d.month : d.month - 1;
  return Period(
    _clamped(d.year, month, startDay),
    _clamped(d.year, month + 1, startDay).addDays(-1),
  );
}

Period nextBudgetMonth(Day d, int startDay) =>
    budgetMonthOf(budgetMonthOf(d, startDay).end.addDays(1), startDay);

/// The Monday-to-Sunday week containing [d].
Period weekOf(Day d) {
  final monday = d.addDays(1 - d.weekday);
  return Period(monday, monday.addDays(6));
}

/// Budget months from the one containing [today] to the one containing [due],
/// both included. At least 1, even when [due] has passed.
int budgetMonthsUntil(Day today, Day due, int startDay) {
  final from = budgetMonthOf(today, startDay).start;
  final to = budgetMonthOf(due, startDay).start;
  final months = (to.year - from.year) * 12 + to.month - from.month + 1;
  return months < 1 ? 1 : months;
}

int _lastDayOf(int year, int month) => DateTime.utc(year, month + 1, 0).day;

Day _clamped(int year, int month, int day) {
  final last = _lastDayOf(year, month);
  return Day._(DateTime.utc(year, month, day > last ? last : day));
}
