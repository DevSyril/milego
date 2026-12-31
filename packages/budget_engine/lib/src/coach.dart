import 'challenge.dart';
import 'day.dart';
import 'envelope_budget.dart';
import 'journal.dart';
import 'models.dart';
import 'project_forecast.dart';
import 'reserves.dart';

const _lateReserveDays = 7;
const _leftoverDays = 5;
const _refusalDays = 14;

/// Declared from the highest priority to the lowest.
enum AdviceRule {
  lateReserve,
  fastEnvelope,
  stalledProject,
  unusualRise,
  smallExpenses,
  likelyLeftover,
}

final class Advice {
  const Advice(this.rule, this.targetId, this.amount);

  final AdviceRule rule;

  /// Id of the reserve, envelope or project concerned.
  final String targetId;

  /// In francs. Its meaning depends on [rule]: missing deposit, new daily
  /// pace, increase, total spent or money left.
  final int amount;

  String get key => '${rule.name}:$targetId';
}

final class AdviceHistory {
  const AdviceHistory({this.shownOn, this.shown, this.refusedOn = const {}});

  final Day? shownOn;
  final Advice? shown;

  /// Last refusal day by [Advice.key].
  final Map<String, Day> refusedOn;
}

/// Every advice that applies today, most important first.
List<Advice> evaluateRules({
  required Journal journal,
  required List<Envelope> envelopes,
  required List<Reserve> reserves,
  Project? project,
  Challenge? activeChallenge,
  required Day today,
  required int startDay,
}) {
  final month = budgetMonthOf(today, startDay);
  final byDue = [...reserves]..sort((a, b) => a.due.compareTo(b.due));
  final daily = envelopes.where((e) => e.type == EnvelopeType.daily).toList()
    ..sort((a, b) => a.position.compareTo(b.position));
  final reducible = daily.where((e) => !e.essential).toList();
  final challengeable = activeChallenge != null
      ? const <Envelope>[]
      : reducible
          .where((e) => proposeChallenge(e, journal, today) != null)
          .toList();
  final projectActive = project != null && project.isRunningOn(today);

  return [
    if (month.daysLeft(today) <= _lateReserveDays)
      for (final r in byDue)
        if (reserveDue(r, journal, today, startDay) case final due when due > 0)
          Advice(AdviceRule.lateReserve, r.id, due),
    for (final e in daily)
      if (_isTooFast(e, journal, today, startDay))
        Advice(
            AdviceRule.fastEnvelope,
            e.id,
            dailyPace(e, envelopeAvailable(e, journal, today, startDay), today,
                startDay)!),
    if (project != null &&
        forecastProject(project, journal, today).status ==
            ForecastStatus.stalled &&
        !needsPlan(project, journal, today))
      Advice(AdviceRule.stalledProject, project.id, 0),
    for (final e in challengeable)
      if (_unusualRise(e, journal, today) case final rise?)
        Advice(AdviceRule.unusualRise, e.id, rise),
    for (final e in challengeable)
      if (_smallExpenses(e, journal, today) case final total?)
        Advice(AdviceRule.smallExpenses, e.id, total),
    if (projectActive && month.daysLeft(today) <= _leftoverDays)
      for (final e in reducible)
        if (e.period == EnvelopePeriod.month)
          if (_likelyLeftover(e, journal, today, startDay) case final left?)
            Advice(AdviceRule.likelyLeftover, e.id, left),
  ];
}

/// At most one advice per day. A refused one stays hidden for 14 days, and
/// one that no longer applies is not replaced before the next day.
Advice? adviceOfTheDay(
    List<Advice> candidates, AdviceHistory history, Day today) {
  bool isRefused(Advice a) {
    final refused = history.refusedOn[a.key];
    return refused != null && today.daysSince(refused) < _refusalDays;
  }

  final shown = history.shownOn == today ? history.shown : null;
  for (final a in candidates) {
    if (shown != null && a.key != shown.key) continue;
    if (!isRefused(a)) return a;
  }
  return null;
}

/// Money a weekly check found missing. It is not spending the coach may judge,
/// so it still counts as money the envelope had.
int _reconciled(Envelope e, Journal j, Period period) => j.movements
    .where((m) =>
        m.kind == MovementKind.adjustment &&
        m.from == e.pocket &&
        period.contains(m.date))
    .fold(0, (sum, m) => sum + m.amount);

/// The spent share is at least 20 points ahead of the elapsed share.
bool _isTooFast(Envelope e, Journal j, Day today, int startDay) {
  final period = e.periodOf(today, startDay);
  final spent = j.spent(e.pocket, period);
  if (spent == 0) return false;
  final available = spent +
      _reconciled(e, j, period) +
      envelopeAvailable(e, j, today, startDay);
  if (available <= 0) return true;
  // spent / available - elapsed / length >= 20 / 100, without division.
  final elapsed = period.daysElapsed(today);
  return 100 * (spent * period.length - elapsed * available) >=
      20 * available * period.length;
}

Period _completeWeek(Day today, int weeksAgo) =>
    weekOf(today.addDays(-7 * weeksAgo));

/// The increase when last week is at least 30 % above the four before it.
int? _unusualRise(Envelope e, Journal j, Day today) {
  final last = j.spent(e.pocket, _completeWeek(today, 1));
  final before =
      Period(_completeWeek(today, 5).start, _completeWeek(today, 2).end);
  if (e.createdOn > before.start) return null;
  final fourWeeks = j.spent(e.pocket, before);
  if (fourWeeks == 0 || last * 4 * 100 < fourWeeks * 130) return null;
  return last - fourWeeks ~/ 4;
}

/// The total when each of the last three weeks has five expenses or more.
int? _smallExpenses(Envelope e, Journal j, Day today) {
  final weeks = [for (var i = 1; i <= 3; i++) _completeWeek(today, i)];
  if (weeks.any((w) => j.expenseCount(e.pocket, w) < 5)) return null;
  return weeks.fold<int>(0, (sum, w) => sum + j.spent(e.pocket, w));
}

/// The money left when less than 70 % of the envelope is spent.
int? _likelyLeftover(Envelope e, Journal j, Day today, int startDay) {
  final left = envelopeAvailable(e, j, today, startDay);
  final period = e.periodOf(today, startDay);
  final spent = j.spent(e.pocket, period);
  final total = spent + _reconciled(e, j, period) + left;
  if (left <= 0 || spent * 100 >= total * 70) return null;
  return left;
}
