import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../../data/names.dart';

/// One user action, whatever the number of movements behind it.
final class HistoryEntry {
  const HistoryEntry({
    required this.operationId,
    required this.date,
    required this.kind,
    required this.title,
    required this.pocket,
    required this.note,
    required this.amount,
    required this.editable,
    required this.removable,
  });

  final String operationId;
  final Day date;
  final MovementKind kind;
  final String title;

  /// Where the money of an expense came from.
  final Pocket? pocket;
  final String? note;

  /// Negative for an expense.
  final int amount;

  /// The expense to change, when the action is nothing more.
  final Movement? editable;
  final bool removable;
}

/// The most recent first.
List<HistoryEntry> historyOf(BudgetSnapshot s) {
  final operations = <String, List<Movement>>{};
  for (final m in s.journal.movements) {
    operations.putIfAbsent(m.operationId, () => []).add(m);
  }
  final entries = [
    for (final movements in operations.values) _entryOf(s, movements),
  ].reversed.toList();
  // Sorting is not stable: the recording order breaks ties.
  final order = {for (final (i, e) in entries.indexed) e.operationId: i};
  return entries..sort((a, b) {
    final byDate = b.date.compareTo(a.date);
    return byDate != 0
        ? byDate
        : order[a.operationId]!.compareTo(order[b.operationId]!);
  });
}

HistoryEntry _entryOf(BudgetSnapshot s, List<Movement> movements) {
  // An expense or an income sums up the transfers recorded with it.
  final main = movements.firstWhere(
    (m) => m.from == null || m.to == null,
    orElse: () => movements.first,
  );
  final total = movements
      .where((m) => m.kind == main.kind)
      .fold(0, (sum, m) => sum + m.amount);
  String route() => '${pocketName(s, main.from!)} → ${pocketName(s, main.to!)}';
  final isExpense = main.kind == MovementKind.expense;

  return HistoryEntry(
    operationId: main.operationId,
    date: main.date,
    kind: main.kind,
    pocket: isExpense ? main.from : null,
    title: switch (main.kind) {
      MovementKind.opening => 'Argent de départ',
      MovementKind.income => 'Argent reçu',
      MovementKind.expense => pocketName(s, main.from!),
      MovementKind.allocation || MovementKind.transfer => route(),
      MovementKind.adjustment =>
        main.to == null ? 'Dépenses non notées' : 'Argent retrouvé',
      MovementKind.closing => 'Fin de période : ${route()}',
    },
    note: main.note,
    amount: main.to == null ? -total : total,
    editable:
        isExpense &&
            movements.length == 1 &&
            main.from!.kind == PocketKind.envelope
        ? main
        : null,
    removable:
        main.kind != MovementKind.opening &&
        main.kind != MovementKind.closing &&
        !movements.any((m) => _isOver(s, m.from) || _isOver(s, m.to)),
  );
}

/// Changing what a finished project received or gave would leave money in a
/// pocket nobody sees any more.
bool _isOver(BudgetSnapshot s, Pocket? pocket) => s.projects.any(
  (p) =>
      p.pocket == pocket &&
      (p.status == ProjectStatus.completed ||
          p.status == ProjectStatus.archived),
);
