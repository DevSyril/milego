import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../data/names.dart';

enum Span { week, month, year }

const noSource = 'Sans source';
const unloggedName = 'Dépenses non notées';

/// What one pocket paid.
final class Share {
  const Share(this.pocket, this.name, this.amount);

  /// Null for the expenses nobody wrote down.
  final Pocket? pocket;
  final String name;
  final int amount;
}

final class SourceLine {
  const SourceLine(this.name, this.amount);

  final String name;
  final int amount;
}

/// What was spent in a part of the period.
final class Bar {
  const Bar(this.range, this.label, this.name, this.amount);

  final Period range;

  /// Under the bar, a few letters at most.
  final String label;

  /// `lundi 5 avril`, in full.
  final String name;
  final int amount;
}

final class Report {
  const Report({
    required this.period,
    required this.title,
    required this.spent,
    required this.received,
    required this.shares,
    required this.bars,
    required this.sources,
    required this.comparison,
    required this.hasBefore,
    required this.hasAfter,
  });

  final Period period;
  final String title;
  final int spent;
  final int received;

  /// The largest first.
  final List<Share> shares;
  final List<Bar> bars;
  final List<SourceLine> sources;

  /// Null when the period before is not fully known.
  final String? comparison;
  final bool hasBefore;
  final bool hasAfter;
}

/// A year is made of the budget months that start in it.
Period periodOf(Span span, Day d, int startDay) {
  switch (span) {
    case Span.week:
      return weekOf(d);
    case Span.month:
      return budgetMonthOf(d, startDay);
    case Span.year:
      final year = budgetMonthOf(d, startDay).start.year;
      Day first(int year) => budgetMonthOf(Day(year, 1, 31), startDay).start;
      return Period(first(year), first(year + 1).addDays(-1));
  }
}

/// A percentage for each amount. They may not add up to 100.
int percentOf(int amount, int total) =>
    total == 0 ? 0 : (amount * 100 / total).round();

bool _isSpending(Movement m) =>
    m.kind == MovementKind.expense ||
    m.kind == MovementKind.adjustment && m.to == null;

Report reportOf(BudgetSnapshot s, Span span, Day anchor, {required Day today}) {
  final startDay = s.settings.startDay;
  final period = periodOf(span, anchor, startDay);
  final byPocket = <Pocket?, int>{};
  final byDay = <Day, int>{};
  final bySource = <String, int>{};
  Day? first;
  for (final m in s.journal.movements) {
    if (first == null || m.date < first) first = m.date;
    if (!period.contains(m.date)) continue;
    if (_isSpending(m)) {
      final pocket = m.kind == MovementKind.expense ? m.from : null;
      byPocket[pocket] = (byPocket[pocket] ?? 0) + m.amount;
      byDay[m.date] = (byDay[m.date] ?? 0) + m.amount;
    } else if (m.kind == MovementKind.income) {
      final source = m.note ?? noSource;
      bySource[source] = (bySource[source] ?? 0) + m.amount;
    }
  }
  final spent = byPocket.values.fold(0, (sum, a) => sum + a);
  return Report(
    period: period,
    title: switch (span) {
      Span.week => formatRange(period, today: today),
      Span.month => formatMonth(period, today: today),
      Span.year => '${period.start.year}',
    },
    spent: spent,
    received: bySource.values.fold(0, (sum, a) => sum + a),
    shares: [
      for (final MapEntry(key: pocket, value: amount) in byPocket.entries)
        Share(
          pocket,
          pocket == null ? unloggedName : pocketName(s, pocket),
          amount,
        ),
    ]..sort((a, b) => _largestFirst(a.amount, b.amount, a.name, b.name)),
    bars: [
      for (final (range, label, name) in _partsOf(span, period, startDay))
        Bar(
          range,
          label,
          name,
          byDay.entries.fold(
            0,
            (sum, e) => range.contains(e.key) ? sum + e.value : sum,
          ),
        ),
    ],
    sources: [
      for (final MapEntry(key: name, value: amount) in bySource.entries)
        SourceLine(name, amount),
    ]..sort((a, b) => _largestFirst(a.amount, b.amount, a.name, b.name)),
    comparison: _comparisonOf(s, span, period, spent, first, today),
    hasBefore: first != null && first < period.start,
    hasAfter: period.end < today,
  );
}

int _largestFirst(int a, int b, String nameA, String nameB) =>
    a == b ? nameA.compareTo(nameB) : b.compareTo(a);

const _weekdays = [
  'lundi',
  'mardi',
  'mercredi',
  'jeudi',
  'vendredi',
  'samedi',
  'dimanche',
];

Iterable<(Period, String, String)> _partsOf(
  Span span,
  Period period,
  int startDay,
) sync* {
  var start = period.start;
  while (start <= period.end) {
    final full = switch (span) {
      Span.week => Period(start, start),
      Span.month => weekOf(start),
      Span.year => budgetMonthOf(start, startDay),
    };
    // The first and the last week of a month may be cut.
    final end = full.end > period.end ? period.end : full.end;
    final range = Period(start, end);
    yield switch (span) {
      Span.week => (
        range,
        _weekdays[start.weekday - 1][0].toUpperCase(),
        '${_weekdays[start.weekday - 1]} ${formatDate(start, today: start)}',
      ),
      Span.month => (
        range,
        start == end ? '${start.day}' : '${start.day}-${end.day}',
        start == end
            ? formatDate(start, today: start)
            : 'du ${formatRange(range, today: end)}',
      ),
      Span.year => (
        range,
        monthName(start.month)[0].toUpperCase(),
        formatMonth(range, today: end),
      ),
    };
    start = end.addDays(1);
  }
}

/// Over the same number of days, while the period is not over.
String? _comparisonOf(
  BudgetSnapshot s,
  Span span,
  Period period,
  int spent,
  Day? first,
  Day today,
) {
  final before = periodOf(span, period.start.addDays(-1), s.settings.startDay);
  if (first == null || first > before.start) return null;
  final isCurrent = period.contains(today);
  final days = isCurrent
      ? min(period.daysElapsed(today), before.length)
      : before.length;
  final known = Period(before.start, before.start.addDays(days - 1));
  final spentBefore = s.journal.movements.fold(
    0,
    (sum, m) => _isSpending(m) && known.contains(m.date) ? sum + m.amount : sum,
  );
  if (spent == 0 && spentBefore == 0) return null;
  final than = isCurrent
      ? "qu'au même moment ${switch (span) {
          Span.week => "de la semaine d'avant",
          Span.month => "du mois d'avant",
          Span.year => "de l'année d'avant",
        }}"
      : switch (span) {
          Span.week => "que la semaine d'avant",
          Span.month => "que le mois d'avant",
          Span.year => "que l'année d'avant",
        };
  final gap = spent - spentBefore;
  return gap == 0
      ? 'Autant $than.'
      : '${formatFrancs(gap.abs())} de ${gap < 0 ? 'moins' : 'plus'} $than.';
}
