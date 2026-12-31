import 'dart:math';

import 'day.dart';
import 'envelope_budget.dart';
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

const _earlyIncomeDays = 5;

/// Whether an income received [today] may be meant for the next month.
bool canFundNextMonth(Day today, int startDay) =>
    budgetMonthOf(today, startDay).daysLeft(today) <= _earlyIncomeDays;

/// Splits [income] between reserves, fixed amounts, then percentages.
/// When money is short, the first of [projects] comes before the others.
///
/// With [forNextMonth], record the result with `fundsFrom` set to the first
/// day of the next budget month.
AllocationProposal proposeAllocation({
  required int income,
  required Journal journal,
  required List<Envelope> envelopes,
  required List<Reserve> reserves,
  List<Project> projects = const [],
  required Day today,
  required int startDay,
  bool forNextMonth = false,
}) {
  if (income <= 0) {
    throw ArgumentError.value(income, 'income', 'must be positive');
  }
  if (forNextMonth && !canFundNextMonth(today, startDay)) {
    throw ArgumentError('Too early to fund the next budget month');
  }
  final from = forNextMonth ? nextBudgetMonth(today, startDay).start : today;
  final month = budgetMonthOf(from, startDay);
  final byDue = [...reserves]..sort((a, b) => a.due.compareTo(b.due));
  final ordered = [...envelopes]..sort((a, b) => a.essential == b.essential
      ? a.position.compareTo(b.position)
      : (a.essential ? -1 : 1));
  final active = [
    for (final p in projects)
      if (p.isRunningOn(from)) p
  ];
  final funded = <(Pocket, Funding)>[
    for (final e in ordered) (e.pocket, e.funding),
    for (final p in active) (p.pocket, p.funding),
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

  // A project never gets more than what it lacks.
  final lacks = {
    for (final p in active) p.pocket: p.target - journal.balance(p.pocket)
  };
  int wantedBy(Pocket pocket, int amount) =>
      min(amount, lacks[pocket] ?? amount);

  for (final r in byDue) {
    give(r.pocket, reserveDue(r, journal, from, startDay));
  }
  for (final e in ordered) {
    if (e.funding case FixedFunding(:final amount)) {
      give(e.pocket, fixedFundingDue(e, amount, journal, from, month));
    }
  }
  for (final p in active) {
    if (p.funding case FixedFunding(:final amount)) {
      // Repayments and withdrawals do not change what was contributed.
      final contributed = journal.received(p.pocket, month,
          const {MovementKind.allocation, MovementKind.transfer});
      give(p.pocket, wantedBy(p.pocket, amount - contributed));
    }
  }
  final base = left;
  for (final (pocket, funding) in funded) {
    if (funding is PercentFunding) {
      give(pocket, wantedBy(pocket, base * funding.percent ~/ 100));
    }
  }

  final given = amounts.values.fold(0, (sum, a) => sum + a);
  return AllocationProposal(amounts, unallocated + income - given);
}
