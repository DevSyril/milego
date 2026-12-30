import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../../core/money.dart';

final class ProjectCard {
  const ProjectCard({
    required this.name,
    required this.status,
    required this.arrival,
    required this.usesPlannedRate,
    required this.needsPlan,
    required this.percent,
    required this.saved,
    required this.target,
    this.stops = const [],
  });

  final String name;
  final ForecastStatus status;
  final Day? arrival;

  /// The date relies on the planned contribution, not on real ones.
  final bool usesPlannedRate;

  /// Too new to be stalled: it only lacks a planned contribution.
  final bool needsPlan;

  /// From 0 to 100, rounded down.
  final int percent;
  final int saved;
  final int target;

  /// The milestones, from 0 to 1.
  final List<double> stops;

  /// From 0 to 1.
  double get progress => (saved / target).clamp(0, 1);
}

final class MilestoneLine {
  const MilestoneLine(this.name, this.amount, this.isReached, this.arrival);

  final String name;
  final int amount;
  final bool isReached;

  /// Null once reached, or without a pace.
  final Day? arrival;
}

/// Money that entered the project, or left it when [amount] is negative.
final class Contribution {
  const Contribution(this.date, this.amount);
  final Day date;
  final int amount;
}

final class ProjectView {
  const ProjectView({
    required this.project,
    required this.card,
    required this.remaining,
    required this.rateText,
    required this.milestones,
    required this.recent,
  });

  final Project project;
  final ProjectCard card;
  final int remaining;

  /// Null without a pace.
  final String? rateText;
  final List<MilestoneLine> milestones;

  /// The last ten, most recent first.
  final List<Contribution> recent;
}

/// The project being followed, active or paused.
Project? followedProject(BudgetSnapshot s) =>
    s.activeProject ??
    s.projects.where((p) => p.status == ProjectStatus.paused).firstOrNull;

ProjectView? projectViewOf(BudgetSnapshot s, Day today) {
  final p = followedProject(s);
  if (p == null) return null;
  final forecast = forecastProject(p, s.journal, today);
  final saved = s.journal.balance(p.pocket);
  final rate = forecast.status == ForecastStatus.onTrack ? forecast.rate : null;
  final perDay = rate == null
      ? null
      : '${formatFrancs(rate.amount ~/ rate.days)} par jour';
  final recent = [
    for (final m in s.journal.movements)
      if (m.to == p.pocket)
        Contribution(m.date, m.amount)
      else if (m.from == p.pocket)
        Contribution(m.date, -m.amount),
  ];

  return ProjectView(
    project: p,
    card: ProjectCard(
      name: p.name,
      status: forecast.status,
      arrival: forecast.arrival,
      usesPlannedRate: forecast.rate?.isPlanned ?? false,
      needsPlan: needsPlan(p, s.journal, today),
      percent: (saved * 100 ~/ p.target).clamp(0, 100),
      saved: saved,
      target: p.target,
      stops: [for (final m in p.milestones) m.amount / p.target],
    ),
    remaining: forecast.remaining,
    rateText: rate == null
        ? null
        : rate.isPlanned
        ? '$perDay, selon ta cotisation prévue'
        : '$perDay en moyenne, sur 3 mois au plus',
    milestones: [
      for (final m in p.milestones)
        MilestoneLine(
          m.name,
          m.amount,
          saved >= m.amount,
          rate == null || saved >= m.amount
              ? null
              : today.addDays(rate.daysFor(m.amount - saved)),
        ),
    ],
    recent: recent.reversed.take(10).toList(),
  );
}

/// Days the active project gains with [amount] more, as the user will see
/// them. Null when one of the two dates is unknown.
int? projectGain(
  BudgetSnapshot s,
  Project project,
  int amount,
  Day today, {
  Pocket from = Pocket.unallocated,
}) {
  if (amount <= 0) return null;
  final before = forecastProject(project, s.journal, today).arrival;
  final after = forecastProject(
    project,
    s.journal.adding([
      Movement(
        id: 'projectGain',
        kind: MovementKind.transfer,
        date: today,
        amount: amount,
        from: from,
        to: project.pocket,
      ),
    ]),
    today,
  ).arrival;
  return before == null || after == null ? null : before.daysSince(after);
}

String projectGainText(int days) => switch (days) {
  <= 0 => "Sans changer la date d'arrivée de ton projet",
  1 => "Ton projet avance d'un jour",
  _ => 'Ton projet avance de $days jours',
};
