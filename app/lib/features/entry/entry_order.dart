import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

const _recentDays = 30;

/// Most used first over the last 30 days, then by position.
List<Envelope> envelopesByUse(BudgetSnapshot s, Day today) {
  final recent = Period(today.addDays(1 - _recentDays), today);
  final uses = {
    for (final e in s.envelopes) e.id: s.journal.expenseCount(e.pocket, recent),
  };
  return [...s.envelopes]..sort((a, b) {
    final byUse = uses[b.id]!.compareTo(uses[a.id]!);
    return byUse != 0 ? byUse : a.position.compareTo(b.position);
  });
}
