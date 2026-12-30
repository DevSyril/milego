import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/providers.dart';
import '../entry/entry_screen.dart';
import '../entry/overspend.dart';
import '../entry/overspend_sheet.dart';
import '../reserves/reserve_view.dart';
import 'history_view.dart';

enum _Action { edit, remove }

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  /// Null when the user gives up.
  Future<bool?> _askDueDate(BuildContext context, Day due, Day today) =>
      showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(
            "Remettre l'échéance au ${formatDate(due, today: today)} ?",
          ),
          content: const Text(
            "L'argent revient dans la réserve. Si la dépense reste à faire, "
            "son ancienne échéance est la bonne.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Non'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Oui'),
            ),
          ],
        ),
      );

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    HistoryEntry entry,
  ) async {
    final repository = ref.read(repositoryProvider);
    final today = ref.read(todayProvider);
    final before = await repository.load();
    final removed = [
      for (final m in before.journal.movements)
        if (m.operationId == entry.operationId) m,
    ];
    if (removed.isEmpty) return;
    if (!context.mounted) return;

    // Paying a repeating reserve moved its due date.
    final previous = reserveBefore(before, removed);
    var goesBack = false;
    if (previous != null) {
      final answer = await _askDueDate(context, previous.due, today);
      if (answer == null || !context.mounted) return;
      goesBack = answer;
    }
    final done = await trySaving(
      context,
      () => repository.revert(
        undo: [entry.operationId],
        reserve: goesBack ? previous : null,
      ),
    );
    if (!done) return;

    // Without an income, some envelopes may now lack money.
    final after = await repository.load();
    final covers = <String>[];
    for (final e in after.envelopes) {
      if (!context.mounted) return;
      if (missingIn(after, e, today) > missingIn(before, e, today)) {
        covers.addAll(await showOverspendSheet(context, e));
      }
    }
    if (!context.mounted) return;
    showUndo(
      context,
      '${entry.title} : supprimé.',
      () => repository.revert(
        undo: covers,
        restore: removed,
        reserve: goesBack ? previous!.next() : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final entries = historyOf(s);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: entries.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Tes dépenses et tes revenus apparaîtront ici.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 4, 96),
              itemCount: entries.length,
              itemBuilder: (context, i) {
                final e = entries[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(e.title, style: text.bodyLarge),
                                Text(
                                  [
                                    formatDay(e.date, today: today),
                                    ?e.note,
                                  ].join(' · '),
                                  style: text.bodyMedium,
                                ),
                              ],
                            ),
                            Text(
                              formatFrancs(e.amount),
                              style: text.titleMedium,
                            ),
                          ],
                        ),
                      ),
                      if (e.removable)
                        PopupMenuButton<_Action>(
                          tooltip: 'Actions',
                          onSelected: (action) => switch (action) {
                            _Action.edit => enterExpense(
                              context,
                              editing: e.editable,
                            ),
                            _Action.remove => _remove(context, ref, e),
                          },
                          itemBuilder: (_) => [
                            if (e.editable != null)
                              const PopupMenuItem(
                                value: _Action.edit,
                                child: Text('Modifier'),
                              ),
                            const PopupMenuItem(
                              value: _Action.remove,
                              child: Text('Supprimer'),
                            ),
                          ],
                        )
                      else
                        const SizedBox(width: 48),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
