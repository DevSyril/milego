import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../../data/names.dart';
import '../project/project_view.dart';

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

/// The first day of the budget: the starting amount already includes what was
/// spent before.
Day budgetStart(BudgetSnapshot s, Day today) {
  final openings = s.journal.movements
      .where((m) => m.kind == MovementKind.opening)
      .map((m) => m.date);
  final days = openings.isNotEmpty
      ? openings
      : [...s.envelopes, ...s.archivedEnvelopes].map((e) => e.createdOn);
  return days.fold(today, (a, b) => a < b ? a : b);
}

/// A weekly envelope that also holds the money of the next weeks shares again
/// what is left between them.
bool reducesLaterWeeks(BudgetSnapshot s, Pocket from, Day today) {
  final e = s.envelopes.where((e) => e.pocket == from).firstOrNull;
  return e != null &&
      e.period == EnvelopePeriod.week &&
      s.journal.balance(from) > availableIn(s, e, today);
}

const laterWeeksText = 'Les semaines suivantes seront réduites';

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
/// With its [name] when there are several.
String projectDelayText(int? days, {String? name}) => switch (days) {
  null => "${name ?? 'Ton projet'} s'éloigne d'autant",
  0 => sameArrivalText(name),
  1 => "${name ?? 'Ton projet'} recule d'un jour",
  _ => '${name ?? 'Ton projet'} recule de $days jours',
};
