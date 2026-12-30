import 'dart:math';

import 'day.dart';
import 'journal.dart';
import 'models.dart';

const _plannedRateDays = 30;
const _stalledDays = 35;

/// A project too new to be stalled, which only lacks a planned contribution.
bool needsPlan(Project p, Journal j, Day today) =>
    p.plannedMonthly == 0 &&
    today.daysSince(p.activeSince) < _stalledDays &&
    forecastProject(p, j, today).status == ForecastStatus.stalled;
const _windowMonths = 3;

/// An exact saving pace: [amount] francs every [days] days.
final class Rate {
  const Rate(this.amount, this.days, {this.isPlanned = false});
  final int amount;
  final int days;

  /// Based on the planned contribution instead of real ones.
  final bool isPlanned;

  /// Days needed to save [target], rounded up.
  int daysFor(int target) => (target * days + amount - 1) ~/ amount;
}

enum ForecastStatus { onTrack, stalled, reached, inactive }

final class ProjectForecast {
  const ProjectForecast._(this.status, this._gap, {this.rate, this.arrival});

  final ForecastStatus status;

  /// Target minus balance: negative when the project holds more than needed.
  final int _gap;

  int get remaining => max(0, _gap);

  /// Null when the project has no measurable pace.
  final Rate? rate;
  final Day? arrival;

  /// How many days later the project arrives after this withdrawal.
  int? daysLost(int withdrawal) {
    final r = rate;
    if (r == null) return null;
    return r.daysFor(max(0, _gap + withdrawal)) - r.daysFor(remaining);
  }

  /// How many days sooner the project arrives after this contribution.
  int? daysGained(int contribution) {
    final r = rate;
    if (r == null) return null;
    return r.daysFor(remaining) - r.daysFor(max(0, remaining - contribution));
  }
}

ProjectForecast forecastProject(Project p, Journal j, Day today) {
  final gap = p.target - j.balance(p.pocket, asOf: today);
  if (!p.isActive) return ProjectForecast._(ForecastStatus.inactive, gap);

  final rate = _rateOf(p, j, today);
  if (gap <= 0) {
    return ProjectForecast._(ForecastStatus.reached, gap,
        rate: rate, arrival: today);
  }
  if (rate == null) return ProjectForecast._(ForecastStatus.stalled, gap);
  return ProjectForecast._(ForecastStatus.onTrack, gap,
      rate: rate, arrival: today.addDays(rate.daysFor(gap)));
}

/// Null when the project is stalled.
Rate? _rateOf(Project p, Journal j, Day today) {
  // A resumed project starts afresh. Money put in on the first day is a
  // starting amount, not a pace.
  final since = p.activeSince;
  final contributions = [
    for (final m in j.movements)
      if (m.to == p.pocket &&
          !m.isRepayment &&
          m.date > since &&
          m.date <= today)
        m,
  ];
  final last = contributions.fold(
      since, (Day latest, m) => m.date > latest ? m.date : latest);
  if (today.daysSince(last) >= _stalledDays) return null;

  final windowStart = _windowStart(today);
  final start = since > windowStart ? since : windowStart;
  final saved = contributions
      .where((m) => m.date > start)
      .fold(0, (sum, m) => sum + m.amount);
  final planned = p.plannedMonthly > 0
      ? Rate(p.plannedMonthly, _plannedRateDays, isPlanned: true)
      : null;

  // Too few contributions to measure a steady pace before three months.
  final isRecent = since > windowStart;
  if (isRecent && planned != null) return planned;
  if (saved > 0 && today.daysSince(since) >= _plannedRateDays) {
    return Rate(saved, today.daysSince(start));
  }
  return planned;
}

/// Three calendar months back, so that a monthly contribution is always
/// counted three times. Month ends map to month ends.
Day _windowStart(Day today) {
  final start = today.addMonths(-_windowMonths);
  if (!today.isLastOfMonth) return start;
  return Day(start.year, start.month, 1).addMonths(1).addDays(-1);
}
