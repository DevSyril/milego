import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

/// An income being shared out, before it is recorded.
final class IncomeDraft {
  IncomeDraft._(this.income, this._unallocatedBefore, Map<Pocket, int> amounts)
    : amounts = Map.unmodifiable(amounts);

  /// Starts from what the engine proposes.
  factory IncomeDraft.propose(
    BudgetSnapshot s, {
    required int income,
    required Day today,
    bool forNextMonth = false,
  }) => IncomeDraft._(
    income,
    s.journal.balance(Pocket.unallocated),
    proposeAllocation(
      income: income,
      journal: s.journal,
      envelopes: s.envelopes,
      reserves: s.reserves,
      projects: s.activeProjects,
      today: today,
      startDay: s.settings.startDay,
      forNextMonth: forNextMonth,
    ).amounts,
  );

  final int income;
  final int _unallocatedBefore;
  final Map<Pocket, int> amounts;

  int get _shared => amounts.values.fold(0, (sum, a) => sum + a);

  int get unallocatedAfter => _unallocatedBefore + income - _shared;

  /// What is shared out beyond the money there is. A lack that existed before
  /// this income is not an excess.
  int get excess => max(0, _shared - max(0, _unallocatedBefore + income));

  IncomeDraft withAmount(Pocket pocket, int amount) =>
      IncomeDraft._(income, _unallocatedBefore, {...amounts, pocket: amount});
}
