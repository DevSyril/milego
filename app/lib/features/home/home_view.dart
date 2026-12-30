import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../entry/overspend.dart';

enum EnvelopeFlag { none, fast, overspent }

final class EnvelopeLine {
  const EnvelopeLine({
    required this.envelope,
    required this.available,
    required this.pace,
    required this.flag,
  });

  final Envelope envelope;

  /// For the current period, negative when overspent.
  final int available;

  /// Null for a single payment envelope.
  final int? pace;
  final EnvelopeFlag flag;
}

final class ProjectCard {
  const ProjectCard({
    required this.name,
    required this.status,
    required this.arrival,
    required this.usesPlannedRate,
    required this.percent,
    required this.saved,
    required this.target,
  });

  final String name;
  final ForecastStatus status;
  final Day? arrival;

  /// The date relies on the planned contribution, not on real ones.
  final bool usesPlannedRate;

  /// From 0 to 100, rounded down.
  final int percent;
  final int saved;
  final int target;
}

final class HomeView {
  const HomeView({
    required this.project,
    required this.unallocated,
    required this.envelopes,
  });

  final ProjectCard? project;
  final int unallocated;
  final List<EnvelopeLine> envelopes;
}

HomeView homeViewOf(BudgetSnapshot s, Day today) {
  final startDay = s.settings.startDay;
  final fast = {
    for (final a in evaluateRules(
      journal: s.journal,
      envelopes: s.envelopes,
      reserves: s.reserves,
      project: s.activeProject,
      activeChallenge: s.activeChallenge,
      today: today,
      startDay: startDay,
    ))
      if (a.rule == AdviceRule.fastEnvelope) a.targetId,
  };
  final project =
      s.activeProject ??
      s.projects.where((p) => p.status == ProjectStatus.paused).firstOrNull;

  return HomeView(
    project: project == null ? null : _cardOf(project, s, today),
    unallocated: s.journal.balance(Pocket.unallocated),
    envelopes: [
      for (final e in s.envelopes)
        if (availableIn(s, e, today) case final available)
          EnvelopeLine(
            envelope: e,
            available: available,
            pace: dailyPace(e, available, today, startDay),
            flag: available < 0
                ? EnvelopeFlag.overspent
                : fast.contains(e.id)
                ? EnvelopeFlag.fast
                : EnvelopeFlag.none,
          ),
    ],
  );
}

ProjectCard _cardOf(Project p, BudgetSnapshot s, Day today) {
  final forecast = forecastProject(p, s.journal, today);
  final saved = s.journal.balance(p.pocket);
  return ProjectCard(
    name: p.name,
    status: forecast.status,
    arrival: forecast.arrival,
    usesPlannedRate: forecast.rate?.isPlanned ?? false,
    percent: (saved * 100 ~/ p.target).clamp(0, 100),
    saved: saved,
    target: p.target,
  );
}
