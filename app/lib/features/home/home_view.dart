import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../entry/overspend.dart';
import '../project/project_view.dart';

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
      project: s.mainProjectOn(today),
      activeChallenge: s.activeChallenge,
      today: today,
      startDay: startDay,
    ))
      if (a.rule == AdviceRule.fastEnvelope) a.targetId,
  };
  return HomeView(
    project: projectViewOf(s, today)?.card,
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
