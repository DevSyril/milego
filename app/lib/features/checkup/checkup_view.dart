import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter/foundation.dart';

import '../entry/overspend.dart';

const _checkupDays = 7;

/// A week after the last check, or after the budget began.
bool isCheckupDue(BudgetSnapshot s, Day today) =>
    today.daysSince(s.settings.reconciledOn ?? budgetStart(s, today)) >=
    _checkupDays;

/// The real money compared with the budget, before it is recorded.
final class CheckupDraft {
  const CheckupDraft({
    required this.actual,
    required this.gap,
    required this.unallocated,
    required this.available,
    this.draws = const {},
  });

  factory CheckupDraft.of(BudgetSnapshot s, int actual, Day today) {
    final startDay = s.settings.startDay;
    final pockets = {
      for (final e in s.envelopes)
        e.pocket: envelopeSpendable(e, s.journal, today, startDay),
      for (final r in s.reserves) r.pocket: s.journal.balance(r.pocket),
      for (final p in s.projects) p.pocket: s.journal.balance(p.pocket),
    };
    return CheckupDraft(
      actual: actual,
      gap: reconciliationGap(s.journal, actual),
      unallocated: s.journal.balance(Pocket.unallocated),
      available: {
        for (final MapEntry(:key, :value) in pockets.entries)
          if (value > 0) key: value,
      },
    );
  }

  final int actual;

  /// Negative when expenses were forgotten.
  final int gap;
  final int unallocated;

  /// What the other pockets can give.
  final Map<Pocket, int> available;

  /// Taken from other pockets than the unallocated one.
  final Map<Pocket, int> draws;

  int get _missing => max(0, -gap);
  int get _drawn => draws.values.fold(0, (sum, a) => sum + a);

  /// What the draws take beyond the missing money.
  int get excess => max(0, _drawn - _missing);

  /// What the unallocated pocket cannot cover.
  int get missingAfterDraws => max(0, _missing - _drawn - max(0, unallocated));

  int get unallocatedAfter =>
      unallocated + (gap > 0 ? gap : min(0, _drawn - _missing));

  /// Whether the user read other figures than the ones of [other].
  bool isOutdatedBy(CheckupDraft other) =>
      gap != other.gap ||
      unallocated != other.unallocated ||
      !mapEquals(available, other.available);

  /// The choices already made, unless they no longer fit.
  CheckupDraft withDrawsOf(CheckupDraft other) {
    final kept = other.draws.entries.fold(
      this,
      (draft, d) => draft.withDraw(d.key, d.value),
    );
    return kept.isValid ? kept : this;
  }

  bool isTooMuch(Pocket pocket) =>
      (draws[pocket] ?? 0) > (available[pocket] ?? 0);

  bool get isValid => excess == 0 && !draws.keys.any(isTooMuch);

  CheckupDraft withDraw(Pocket pocket, int amount) => CheckupDraft(
    actual: actual,
    gap: gap,
    unallocated: unallocated,
    available: available,
    draws: {...draws, pocket: amount}..removeWhere((_, a) => a == 0),
  );
}
