import 'dart:math';

import 'day.dart';
import 'journal.dart';
import 'models.dart';

/// What the envelope holds, without the money allocated for a later month.
/// Negative when it is overspent, even if later money is already there.
int envelopeSpendable(Envelope e, Journal j, Day today, int startDay) {
  final pocket = e.pocket;
  final horizon = budgetMonthOf(_anchor(e, today), startDay).end;
  final movements = [
    for (final (i, m) in j.movements.indexed)
      if ((m.from == pocket || m.to == pocket) && m.date <= today) (i, m),
  ]..sort((a, b) {
      final byDate = a.$2.date.compareTo(b.$2.date);
      return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
    });

  int free = 0;
  int held = 0;
  for (final (_, m) in movements) {
    if (m.to == pocket) {
      if (m.kind == MovementKind.allocation && m.fundedOn > horizon) {
        held += m.amount;
      } else {
        free += m.amount;
      }
    } else {
      // Money moved elsewhere may come from the later month. An expense may
      // not: it has to show up as overspending.
      final int fromHeld = m.kind == MovementKind.transfer
          ? min(held, max(0, m.amount - max(0, free)))
          : 0;
      held -= fromHeld;
      free -= m.amount - fromHeld;
    }
  }
  return free;
}

/// What is left for the current period, negative when it is overspent.
///
/// A weekly envelope fed by income holds the money of several weeks: it is
/// shared equally between this week and the next ones of the month. Money the
/// user adds during the week is all for this week.
int envelopeAvailable(Envelope e, Journal j, Day today, int startDay) {
  final spendable = envelopeSpendable(e, j, today, startDay);
  if (e.period == EnvelopePeriod.month || e.funding is NoFunding) {
    return spendable;
  }
  final week = weekOf(today);
  final month = budgetMonthOf(_anchor(e, today), startDay);
  final weeks = _weeksOf(e, month).where((w) => w.start >= week.start).length;
  final soFar = Period(week.start, today);
  final spent = j.spent(e.pocket, soFar);
  final added = j.movements
      .where((m) =>
          m.kind == MovementKind.transfer &&
          m.to == e.pocket &&
          soFar.contains(m.date))
      .fold(0, (sum, m) => sum + m.amount);
  final shared = spendable + spent - added;
  return (shared < 0 ? shared : shared ~/ weeks) + added - spent;
}

/// What a fixed [amount] still requires for [month], as seen on [today].
/// The amount is per month, or per week for a weekly envelope.
int fixedFundingDue(
    Envelope e, int amount, Journal j, Day today, Period month) {
  if (e.period == EnvelopePeriod.month) {
    return max(0, amount - max(0, j.funded(e.pocket, month)));
  }
  final paid = j.received(e.pocket, month, const {MovementKind.allocation});
  final weeks = _weeksOf(e, month);
  final remaining = weeks.where((w) => w.end >= today).length;
  return max(0, min(amount * weeks.length - paid, amount * remaining));
}

/// A week belongs to the month of its Monday, or of the creation day for the
/// week in which the envelope was created.
List<Period> _weeksOf(Envelope e, Period month) => [
      for (var w = weekOf(month.start);
          w.start <= month.end;
          w = weekOf(w.end.addDays(1)))
        if (w.end >= e.createdOn && month.contains(_anchor(e, w.start))) w,
    ];

Day _anchor(Envelope e, Day d) {
  if (e.period == EnvelopePeriod.month) return d;
  final monday = weekOf(d).start;
  return monday > e.createdOn ? monday : e.createdOn;
}
