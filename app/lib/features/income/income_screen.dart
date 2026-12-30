import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/bottom_action.dart';
import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/names.dart';
import '../../data/providers.dart';
import 'income_draft.dart';

/// The amount received, then where it goes.
class IncomeScreen extends ConsumerStatefulWidget {
  const IncomeScreen({super.key});

  @override
  ConsumerState<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends ConsumerState<IncomeScreen> {
  int _income = 0;
  bool _forNextMonth = false;

  /// Null while the amount is being typed.
  IncomeDraft? _draft;

  /// The day the proposal was made for.
  late Day _on;

  /// Changes with each new proposal, so that the fields show it.
  int _proposal = 0;
  bool _saving = false;

  void _propose(BudgetSnapshot s, {required bool forNextMonth}) => setState(() {
    _on = ref.read(todayProvider);
    _forNextMonth = forNextMonth && canFundNextMonth(_on, s.settings.startDay);
    _draft = IncomeDraft.propose(
      s,
      income: _income,
      today: _on,
      forNextMonth: _forNextMonth,
    );
    _proposal++;
  });

  Future<void> _confirm(BudgetSnapshot s, IncomeDraft draft) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final repository = ref.read(repositoryProvider);
      final movements = receiveIncome(
        income: draft.income,
        unallocated: s.journal.balance(Pocket.unallocated),
        amounts: draft.amounts,
        on: _on,
        fundsFrom: _forNextMonth
            ? nextBudgetMonth(_on, s.settings.startDay).start
            : null,
        newId: ref.read(newIdProvider),
      );
      final saved = await trySaving(
        context,
        () => repository.record(movements),
      );
      if (!mounted) return;
      if (!saved) {
        setState(() => _saving = false);
        return;
      }
      showUndo(
        context,
        '${formatFrancs(draft.income)} reçus et répartis.',
        () => repository.undoOperation(movements.first.operationId),
      );
      // Stays blocked: the screen is closing.
      Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final draft = _draft;
    return PopScope(
      canPop: draft == null || _saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _draft = null);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(draft == null ? 'Argent reçu' : 'Répartir')),
        body: SingleChildScrollView(
          key: ValueKey(draft == null),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: draft == null
                ? [
                    AmountField(
                      label: 'Montant reçu',
                      autofocus: true,
                      initial: _income,
                      onChanged: (v) => setState(() => _income = v),
                    ),
                  ]
                : _shares(s, draft),
          ),
        ),
        bottomNavigationBar: draft == null
            ? BottomAction(
                label: 'Continuer',
                onPressed: _income > 0
                    ? () => _propose(s, forNextMonth: _forNextMonth)
                    : null,
              )
            : BottomAction(
                label: 'Confirmer',
                onPressed: draft.excess == 0 && !_saving
                    ? () => _confirm(s, draft)
                    : null,
              ),
      ),
    );
  }

  List<Widget> _shares(BudgetSnapshot s, IncomeDraft draft) {
    final theme = Theme.of(context);
    final startDay = s.settings.startDay;
    final pockets = [
      for (final r in s.reserves) r.pocket,
      for (final e in s.envelopes) e.pocket,
      if (s.activeProject case final p?) p.pocket,
    ];
    return [
      if (canFundNextMonth(_on, startDay)) ...[
        Text(
          'Cet argent est pour quel mois ?',
          style: theme.textTheme.titleMedium,
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final (next, month) in [
              (false, budgetMonthOf(_on, startDay)),
              (true, nextBudgetMonth(_on, startDay)),
            ])
              ChoiceChip(
                label: Text(_nameOf(month)),
                selected: next == _forNextMonth,
                onSelected: (_) => _propose(s, forNextMonth: next),
              ),
          ],
        ),
        const SizedBox(height: 16),
      ],
      for (final p in pockets)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: AmountField(
            key: ValueKey((_proposal, p)),
            label: pocketName(s, p),
            initial: draft.amounts[p] ?? 0,
            onChanged: (v) => setState(() => _draft = _draft!.withAmount(p, v)),
          ),
        ),
      if (draft.excess > 0)
        Row(
          children: [
            Icon(Icons.error_outline, color: theme.colorScheme.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${formatFrancs(draft.excess)} en trop',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ],
        )
      else ...[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text('À répartir', style: theme.textTheme.titleMedium),
            Text(
              formatFrancs(draft.unallocatedAfter),
              style: theme.textTheme.titleLarge,
            ),
          ],
        ),
        if (draft.unallocatedAfter < 0)
          const Text('Ce revenu réduit le manque, sans le combler.'),
      ],
    ];
  }
}

/// `mai`, or `25 avril au 24 mai` when months start on another day.
String _nameOf(Period month) => month.start.day == 1
    ? monthName(month.start.month)
    : '${formatDate(month.start, today: month.start)} au '
          '${formatDate(month.end, today: month.end)}';
