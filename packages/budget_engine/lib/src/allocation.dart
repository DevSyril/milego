import 'dart:math';

import 'day.dart';
import 'journal.dart';
import 'models.dart';
import 'reserves.dart';

final class AllocationProposal {
  AllocationProposal(Map<Pocket, int> amounts, this.unallocatedAfter)
      : amounts = Map.unmodifiable(amounts);

  /// Positive amounts only, in allocation order.
  final Map<Pocket, int> amounts;

  /// Unallocated balance once the income and [amounts] are recorded.
  final int unallocatedAfter;
}

/// Splits [income] between reserves, fixed amounts, then percentages.
AllocationProposal proposeAllocation({
  required int income,
  required Journal journal,
  required List<Envelope> envelopes,
  required List<Reserve> reserves,
  Project? project,
  required Day today,
  required int startDay,
}) {
  if (income <= 0) {
    throw ArgumentError.value(income, 'income', 'must be positive');
  }
  final month = budgetMonthOf(today, startDay);
  final byDue = [...reserves]..sort((a, b) => a.due.compareTo(b.due));
  final ordered = [...envelopes]..sort((a, b) => a.essential == b.essential
      ? a.position.compareTo(b.position)
      : (a.essential ? -1 : 1));
  final funded = <(Pocket, Funding)>[
    for (final e in ordered) (e.pocket, e.funding),
    if (project != null && project.isActive) (project.pocket, project.funding),
  ];

  final percentTotal = funded.fold(
      0,
      (sum, f) =>
          sum +
          (f.$2 is PercentFunding ? (f.$2 as PercentFunding).percent : 0));
  if (percentTotal > 100) {
    throw ArgumentError('Percentages add up to $percentTotal');
  }

  final unallocated = journal.balance(Pocket.unallocated);
  int left = max(0, income + min(0, unallocated));
  final amounts = <Pocket, int>{};
  void give(Pocket pocket, int wanted) {
    final amount = min(wanted, left);
    if (amount <= 0) return;
    amounts[pocket] = amount;
    left -= amount;
  }

  for (final r in byDue) {
    give(r.pocket, reserveDue(r, journal, today, startDay));
  }
  for (final (pocket, funding) in funded) {
    if (funding is FixedFunding) {
      give(pocket, funding.amount - max(0, journal.funded(pocket, month)));
    }
  }
  final base = left;
  for (final (pocket, funding) in funded) {
    if (funding is PercentFunding) give(pocket, base * funding.percent ~/ 100);
  }

  final given = amounts.values.fold(0, (sum, a) => sum + a);
  return AllocationProposal(amounts, unallocated + income - given);
}
