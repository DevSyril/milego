import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../entry/overspend.dart';

/// How the app is used, without any amount.
final class UsageStats {
  const UsageStats({
    required this.entriesPerWeek,
    required this.medianEntryMillis,
    required this.affordCount,
    required this.contributionCount,
  });

  /// From the first week of the budget to the current one.
  final List<int> entriesPerWeek;

  /// Null when no entry was timed.
  final int? medianEntryMillis;
  final int affordCount;
  final int contributionCount;
}

UsageStats statsOf(BudgetSnapshot s, Day today) {
  final start = budgetStart(s, today);
  final weeks = List.filled(today.daysSince(start) ~/ 7 + 1, 0);
  final durations = <int>[];
  // What the project starts with is not a contribution.
  final openings = {
    for (final m in s.journal.movements)
      if (m.kind == MovementKind.opening) m.operationId,
  };
  var affordCount = 0;
  for (final u in s.usage) {
    switch (u.kind) {
      case UsageKind.afford:
        affordCount++;
      case UsageKind.entry:
        final days = u.on.daysSince(start);
        if (days >= 0 && days ~/ 7 < weeks.length) weeks[days ~/ 7]++;
        if (u.millis case final millis?) durations.add(millis);
    }
  }
  return UsageStats(
    entriesPerWeek: weeks,
    medianEntryMillis: _median(durations..sort()),
    affordCount: affordCount,
    contributionCount: s.journal.movements
        .where((m) => _isContribution(m) && !openings.contains(m.operationId))
        .length,
  );
}

/// A choice of the user, unlike what is left at the end of a period.
bool _isContribution(Movement m) =>
    m.to?.kind == PocketKind.project &&
    !m.isRepayment &&
    (m.kind == MovementKind.allocation || m.kind == MovementKind.transfer);

int? _median(List<int> sorted) {
  if (sorted.isEmpty) return null;
  final middle = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[middle]
      : (sorted[middle - 1] + sorted[middle]) ~/ 2;
}

/// `6400` becomes `6,4 s`.
String formatSeconds(int millis) {
  final tenths = (millis / 100).round();
  return '${tenths ~/ 10},${tenths % 10} s';
}
