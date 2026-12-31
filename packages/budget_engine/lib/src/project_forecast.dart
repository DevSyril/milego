import 'dart:math';

import 'day.dart';
import 'journal.dart';
import 'models.dart';

const _plannedRateDays = 30;
const _stalledDays = 35;

/// A project too new to be stalled, which only lacks a planned contribution.
bool needsPlan(Project p, Journal j, Day today) =>
    p.plannedMonthly == 0 &&
    today.daysSince(p.activeSinceOn(today)) < _stalledDays &&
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

enum ForecastStatus { onTrack, stalled, reached, inactive, suspended }

final class ProjectForecast {
  const ProjectForecast._(this.status, this._project, this._today, this._gap,
      {this.rate});

  final ForecastStatus status;
  final Project _project;
  final Day _today;

  /// Target minus balance: negative when the project holds more than needed.
  final int _gap;

  int get remaining => max(0, _gap);

  /// Null when the project has no measurable pace.
  final Rate? rate;

  /// Null without a pace, unless the target is reached.
  Day? get arrival =>
      status == ForecastStatus.reached ? _today : arrivalOf(remaining);

  /// The day the project gets [missing] francs more. Null without a pace.
  Day? arrivalOf(int missing) {
    final r = rate;
    return r == null ? null : _dayAfter(r.daysFor(max(0, missing)));
  }

  /// How many days later the project arrives after this withdrawal.
  int? daysLost(int withdrawal) =>
      arrivalOf(_gap + withdrawal)?.daysSince(arrivalOf(remaining)!);

  /// How many days sooner the project arrives after this contribution.
  int? daysGained(int contribution) =>
      arrivalOf(remaining)?.daysSince(arrivalOf(remaining - contribution)!);

  /// The day reached after [days] days of saving, suspensions skipped.
  Day _dayAfter(int days) {
    var day = _today;
    var left = days;
    for (final s in _project.suspensions) {
      if (s.until <= day) continue;
      final before = s.start > day ? s.start.daysSince(day) : 0;
      if (left <= before) break;
      left -= before;
      day = s.until;
    }
    return day.addDays(left);
  }
}

ProjectForecast forecastProject(Project p, Journal j, Day today) {
  final gap = p.target - j.balance(p.pocket, asOf: today);
  ProjectForecast forecast(ForecastStatus status, [Rate? rate]) =>
      ProjectForecast._(status, p, today, gap, rate: rate);
  if (!p.isActive) return forecast(ForecastStatus.inactive);

  final isSuspended = p.isSuspendedOn(today);
  // It will start afresh, at the planned pace.
  final rate = isSuspended ? _plannedRate(p) : _rateOf(p, j, today);
  if (gap <= 0) return forecast(ForecastStatus.reached, rate);
  if (isSuspended) return forecast(ForecastStatus.suspended, rate);
  return rate == null
      ? forecast(ForecastStatus.stalled)
      : forecast(ForecastStatus.onTrack, rate);
}

/// What [p] needs each month to be ready on its deadline, suspensions skipped,
/// rounded up. All that is missing when less than a month of saving is left.
/// Null when there is nothing to advise.
int? monthlyToDeadline(Project p, Journal j, Day today) {
  final deadline = p.deadline;
  final missing = p.target - j.balance(p.pocket, asOf: today);
  if (deadline == null || !p.isActive || missing <= 0) return null;
  var days = deadline.daysSince(today);
  for (final s in p.suspensions) {
    final start = s.start > today ? s.start : today;
    final until = s.until < deadline ? s.until : deadline;
    if (until > start) days -= until.daysSince(start);
  }
  if (days <= 0) return null;
  return days < _plannedRateDays
      ? missing
      : (missing * _plannedRateDays + days - 1) ~/ days;
}

Rate? _plannedRate(Project p) => p.plannedMonthly > 0
    ? Rate(p.plannedMonthly, _plannedRateDays, isPlanned: true)
    : null;

/// Null when the project is stalled.
Rate? _rateOf(Project p, Journal j, Day today) {
  // A resumed project starts afresh. Money put in on the first day is a
  // starting amount, not a pace.
  final since = p.activeSinceOn(today);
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
  final planned = _plannedRate(p);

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
