import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/dates.dart';
import '../../core/envelope_paper.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_dialog.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/pocket_icon.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/names.dart';
import '../../data/providers.dart';
import '../entry/entry_screen.dart';
import '../entry/overspend.dart';
import '../entry/overspend_sheet.dart';
import '../reserves/reserve_view.dart';
import 'history_view.dart';

enum _Action { edit, remove }

/// Every movement, or what [pocket] paid during [period].
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key}) : pocket = null, period = null;

  const HistoryScreen.of(Pocket this.pocket, Period this.period, {super.key});

  final Pocket? pocket;
  final Period? period;

  /// Null when the user gives up.
  Future<bool?> _askDueDate(BuildContext context, Day due, Day today) =>
      showDialog<bool>(
        context: context,
        builder: (context) => MilegoDialog(
          title: "Remettre l'échéance au ${formatDate(due, today: today)} ?",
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
    final entries = switch ((pocket, period)) {
      (final pocket?, final period?) => [
        for (final e in historyOf(s))
          if (e.pocket == pocket && period.contains(e.date)) e,
      ],
      _ => historyOf(s),
    };
    final margin = pageMargin(context);

    return Scaffold(
      appBar: milegoBar(
        context,
        title: switch (pocket) {
          null => 'Tous les mouvements',
          final pocket => pocketName(s, pocket),
        },
      ),
      body: ListView.builder(
        padding: EdgeInsets.fromLTRB(
          margin,
          0,
          margin,
          MediaQuery.paddingOf(context).bottom + 24,
        ),
        itemCount: entries.isEmpty ? 1 : entries.length,
        itemBuilder: (context, i) {
          if (entries.isEmpty) return _Empty(isFiltered: pocket != null);
          final e = entries[i];
          // One row each, however long the history is.
          final isFirst = i == 0 || entries[i - 1].date != e.date;
          final isLast =
              i == entries.length - 1 || entries[i + 1].date != e.date;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isFirst) SectionTitle(_dayOf(e.date, today), top: 20),
              _EntryRow(
                e,
                isFirst: isFirst,
                isLast: isLast,
                onEdit: e.editable == null
                    ? null
                    : () => enterExpense(context, editing: e.editable),
                onRemove: e.removable ? () => _remove(context, ref, e) : null,
              ),
            ],
          );
        },
      ),
    );
  }

  static String _dayOf(Day date, Day today) {
    final day = formatDay(date, today: today);
    return day[0].toUpperCase() + day.substring(1);
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow(
    this.entry, {
    required this.isFirst,
    required this.isLast,
    required this.onEdit,
    required this.onRemove,
  });

  final HistoryEntry entry;

  /// Of its day.
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isIncome =
        entry.kind == MovementKind.income ||
        entry.kind == MovementKind.adjustment && entry.amount > 0;
    const corner = Radius.circular(Radii.card);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.vertical(
          top: isFirst ? corner : Radius.zero,
          bottom: isLast ? corner : Radius.zero,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: isFirst ? 6 : 0, bottom: isLast ? 6 : 0),
        child: Row(
          children: [
            Expanded(
              child: ListRow(
                end: 4,
                leading: isLargeText(context) ? null : _icon(),
                title: Text(entry.title),
                subtitle: switch (entry.note) {
                  null => null,
                  final note => Text(note),
                },
                value: Text(
                  formatFrancs(entry.amount),
                  style: isIncome ? TextStyle(color: c.action) : null,
                ),
              ),
            ),
            if (onRemove != null)
              PopupMenuButton<_Action>(
                tooltip: 'Actions',
                icon: Icon(
                  MilegoIcons.ellipsisVertical,
                  size: 20,
                  color: c.softInk,
                ),
                onSelected: (action) => switch (action) {
                  _Action.edit => onEdit!(),
                  _Action.remove => onRemove!(),
                },
                itemBuilder: (_) => [
                  if (onEdit != null)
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
      ),
    );
  }

  Widget _icon() {
    final pocket = entry.pocket;
    if (pocket != null &&
        entry.kind == MovementKind.expense &&
        pocket.kind != PocketKind.unallocated) {
      return PocketIcon(pocket, name: entry.title);
    }
    return _MoveIcon(switch (entry.kind) {
      MovementKind.opening || MovementKind.income => MilegoIcons.arrowDownLeft,
      MovementKind.adjustment when entry.amount > 0 =>
        MilegoIcons.arrowDownLeft,
      MovementKind.adjustment || MovementKind.expense => MilegoIcons.minus,
      MovementKind.allocation ||
      MovementKind.transfer ||
      MovementKind.closing => MilegoIcons.arrowLeftRight,
    });
  }
}

class _MoveIcon extends StatelessWidget {
  const _MoveIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 40,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.mint,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: context.colors.onMint),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.isFiltered});

  final bool isFiltered;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 72),
    child: Column(
      children: [
        SizedBox(
          width: 120,
          child: EnvelopePaper(
            art: null,
            lining: Art.other.lining(isDark: context.colors.isDark),
            width: 120,
            top: 34,
            minHeight: 96,
            child: const SizedBox.shrink(),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          isFiltered
              ? 'Plus rien ici sur cette période.'
              : 'Tes dépenses et tes revenus apparaîtront ici.',
          style: context.text.bodyLarge!.copyWith(
            color: context.colors.softInk,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
