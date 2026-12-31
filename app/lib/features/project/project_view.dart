import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/of_name.dart';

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
    this.resumesOn,
    this.deadline,
    this.elapsed,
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

  /// The day a suspended project starts again.
  final Day? resumesOn;

  /// Null when there is none, or nothing left to wait for.
  final Day? deadline;

  /// How much of the time until [deadline] is gone, from 0 to 1.
  final double? elapsed;

  /// From 0 to 1.
  double get progress => (saved / target).clamp(0, 1);
}

/// The time left, in large.
String countdownText(Day deadline, Day today) =>
    switch (deadline.daysSince(today)) {
      < 0 => 'Échéance passée',
      0 => "C'est aujourd'hui",
      1 => 'Demain',
      final days => '$days jours',
    };

/// What goes below [countdownText].
String countdownDetail(Day deadline, Day today) =>
    switch (deadline.daysSince(today)) {
      -1 => 'depuis hier',
      < 0 && final days => 'depuis ${-days} jours',
      <= 1 => 'Échéance le ${formatDate(deadline, today: today)}',
      _ => 'avant le ${formatDate(deadline, today: today)}',
    };

/// The estimated arrival of a project with a deadline, compared with it while
/// it is not over. Otherwise what stops it.
String underCountdownText(ProjectCard card, Day today) {
  final arrival = card.arrival;
  switch (card.status) {
    case ForecastStatus.reached:
      return 'Objectif atteint';
    case ForecastStatus.inactive:
      return 'En pause';
    case ForecastStatus.suspended:
      return 'Suspendu · ${resumeText(card, today)}';
    case ForecastStatus.stalled:
      return card.needsPlan
          ? "Indique une cotisation pour voir ta date d'arrivée"
          : "Projet à l'arrêt";
    case ForecastStatus.onTrack:
      break;
  }
  if (arrival == null) return '';
  final deadline = card.deadline!;
  return [
    'Arrivée estimée : ${formatDate(arrival, today: today)}',
    if (deadline >= today)
      switch (arrival.daysSince(deadline)) {
        0 => "à l'heure",
        1 => '1 jour trop tard',
        -1 => "1 jour d'avance",
        final late when late > 0 => '$late jours trop tard',
        final early => "${-early} jours d'avance",
      },
  ].join(' · ');
}

/// What [p] needs to be ready in time. Null when there is nothing to say.
String? neededText(Project p, Journal journal, Day today) {
  final amount = monthlyToDeadline(p, journal, today);
  if (amount == null) return null;
  final missing = p.target - journal.balance(p.pocket, asOf: today);
  return "Pour être à l'heure : ${formatFrancs(amount)} "
      "${amount >= missing ? "d'ici là" : 'par mois'}";
}

/// Where a project stands, in a few words.
String projectStateText(ProjectCard card, Day today) => switch (card.status) {
  ForecastStatus.reached => 'Objectif atteint',
  ForecastStatus.inactive => 'En pause',
  ForecastStatus.suspended =>
    'Suspendu, reprend le ${formatDate(card.resumesOn!, today: today)}',
  ForecastStatus.stalled =>
    card.needsPlan ? 'Sans cotisation prévue' : "À l'arrêt",
  ForecastStatus.onTrack => switch (card.arrival) {
    null => '',
    final day => 'Vers le ${formatDate(day, today: today)}',
  },
};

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
    required this.needed,
    required this.advisedMonthly,
    required this.milestones,
    required this.recent,
  });

  final Project project;
  final ProjectCard card;
  final int remaining;

  /// Null without a pace.
  final String? rateText;

  /// What it takes to be ready in time, when it will not be.
  final String? needed;

  /// A larger contribution that would be enough. Null without one.
  final int? advisedMonthly;
  final List<MilestoneLine> milestones;

  /// The last ten, most recent first.
  final List<Contribution> recent;
}

/// When a project suspended on [today] starts again, and what follows.
String resumeText(ProjectCard card, Day today) => [
  'Reprend le ${formatDate(card.resumesOn!, today: today)}',
  if (card.arrival case final day?)
    'arrivée vers le ${formatDate(day, today: today)}',
].join(' · ');

/// The projects under way: the main one, the other active ones, the suspended
/// ones, the paused ones.
List<Project> openProjects(BudgetSnapshot s, Day today) => [
  ...s.activeProjectsOn(today),
  ...s.projects.where((p) => p.status == ProjectStatus.paused),
];

/// The project put first, active or paused.
Project? followedProject(BudgetSnapshot s, Day today) =>
    openProjects(s, today).firstOrNull;

/// The name of the project of [pocket], when "your project" could be another.
String? projectNameIn(BudgetSnapshot s, Pocket? pocket, Day today) {
  final open = openProjects(s, today);
  return open.length < 2
      ? null
      : open.where((p) => p.pocket == pocket).firstOrNull?.name;
}

/// [project], or the one put first.
ProjectView? projectViewOf(BudgetSnapshot s, Day today, [Project? project]) {
  final p = project ?? followedProject(s, today);
  if (p == null) return null;
  final forecast = forecastProject(p, s.journal, today);
  final saved = s.journal.balance(p.pocket);
  final rate = forecast.status == ForecastStatus.onTrack ? forecast.rate : null;
  final perDay = rate == null
      ? null
      : '${formatFrancs(rate.amount ~/ rate.days)} par jour';
  final deadline = p.deadline;
  final arrival = forecast.arrival;
  final isLate = deadline != null && (arrival == null || arrival > deadline);
  final monthly = isLate ? monthlyToDeadline(p, s.journal, today) : null;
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
      resumesOn: p.isSuspendedOn(today) ? p.suspensionOn(today)!.until : null,
      deadline: forecast.status == ForecastStatus.reached ? null : deadline,
      elapsed: p.elapsedOn(today),
    ),
    remaining: forecast.remaining,
    needed: isLate ? neededText(p, s.journal, today) : null,
    advisedMonthly:
        monthly != null &&
            monthly < forecast.remaining &&
            monthly > p.plannedMonthly
        ? monthly
        : null,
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
          saved >= m.amount || !p.isActive
              ? null
              : forecast.arrivalOf(m.amount - saved),
        ),
    ],
    recent: recent.reversed.take(10).toList(),
  );
}

/// Days [project] gains with [amount] more, as the user will see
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

/// With the [name] of the project when there are several.
String projectGainText(int days, {String? name}) => switch (days) {
  <= 0 => sameArrivalText(name),
  1 => "${name ?? 'Ton projet'} avance d'un jour",
  _ => '${name ?? 'Ton projet'} avance de $days jours',
};

String sameArrivalText(String? name) =>
    "Sans changer la date d'arrivée ${ofName(name ?? 'ton projet')}";
