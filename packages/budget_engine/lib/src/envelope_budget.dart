import 'dart:math';

import 'day.dart';
import 'journal.dart';
import 'models.dart';

/// What the envelope holds, without the money meant for a later month.
int envelopeSpendable(Envelope e, Journal j, Day today, int startDay) {
  final anchor = _anchor(e, today);
  final horizon = e.period == EnvelopePeriod.week && e.funding is NoFunding
      ? weekOf(today).end
      : budgetMonthOf(anchor, startDay).end;
  final balance = j.balance(e.pocket, asOf: today);
  final held = j.heldAfter(e.pocket, horizon, asOf: today);
  return balance - min(held, max(0, balance));
}

/// What is left for the current period, negative when it is overspent.
///
/// A weekly envelope fed by income holds the money of several weeks: it is
/// shared equally between this week and the next ones of the month.
int envelopeAvailable(Envelope e, Journal j, Day today, int startDay) {
  final spendable = envelopeSpendable(e, j, today, startDay);
  if (e.period == EnvelopePeriod.month || e.funding is NoFunding) {
    return spendable;
  }
  final week = weekOf(today);
  final month = budgetMonthOf(_anchor(e, today), startDay);
  final weeks = _weeksOf(e, month).where((w) => w.start >= week.start).length;
  final spent = j.spent(e.pocket, Period(week.start, today));
  final total = spendable + spent;
  return (total < 0 ? total : total ~/ weeks) - spent;
}

/// What a fixed [amount] still requires for [month], as seen on [today].
/// The amount is per month, or per week for a weekly envelope.
int fixedFundingDue(
    Envelope e, int amount, Journal j, Day today, Period month) {
  final paid = max(0, j.funded(e.pocket, month));
  if (e.period == EnvelopePeriod.month) return max(0, amount - paid);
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
