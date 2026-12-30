import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../../data/names.dart';

/// A pocket that can help an overspent envelope.
final class CoverSource {
  const CoverSource({
    required this.pocket,
    required this.name,
    required this.amount,
    this.projectDelayDays,
  });

  final Pocket pocket;
  final String name;

  /// At most what is missing.
  final int amount;

  /// Null when the source is not a project, or when it has no pace.
  final int? projectDelayDays;
}

int availableIn(BudgetSnapshot s, Envelope e, Day today) =>
    envelopeAvailable(e, s.journal, today, s.settings.startDay);

/// What [overspent] lacks today, 0 when it lacks nothing.
int missingIn(BudgetSnapshot s, Envelope overspent, Day today) =>
    max(0, -availableIn(s, overspent, today));

/// The project comes last: using it delays the goal.
List<CoverSource> coverSources(
  BudgetSnapshot s,
  Envelope overspent,
  Day today,
) {
  final missing = missingIn(s, overspent, today);
  final held = <Pocket, int>{
    Pocket.unallocated: s.journal.balance(Pocket.unallocated),
    for (final e in s.envelopes)
      if (e.id != overspent.id) e.pocket: availableIn(s, e, today),
    for (final r in s.reserves) r.pocket: s.journal.balance(r.pocket),
    for (final p in s.projects) p.pocket: s.journal.balance(p.pocket),
  };
  return [
    for (final MapEntry(key: pocket, value: amount) in held.entries)
      if (min(amount, missing) case final share when share > 0)
        CoverSource(
          pocket: pocket,
          name: pocketName(s, pocket),
          amount: share,
          projectDelayDays: projectDelay(s, pocket, share, today),
        ),
  ];
}

/// Days lost if [amount] leaves [pocket]. Null outside a moving project.
int? projectDelay(BudgetSnapshot s, Pocket pocket, int amount, Day today) {
  final project = s.projects.where((p) => p.pocket == pocket).firstOrNull;
  if (project == null) return null;
  return forecastProject(project, s.journal, today).daysLost(amount);
}

/// What taking money from the project means, in words.
String projectDelayText(int? days) => switch (days) {
  null => "Ton projet s'éloigne d'autant",
  0 => "Sans changer la date d'arrivée de ton projet",
  1 => "Ton projet recule d'un jour",
  _ => 'Ton projet recule de $days jours',
};
