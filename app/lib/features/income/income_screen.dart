import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/bottom_action.dart';
import '../../core/choice.dart';
import '../../core/dates.dart';
import '../../core/layout.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../../core/pocket_icon.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/names.dart';
import '../../data/providers.dart';
import 'income_draft.dart';
import 'income_source.dart';

/// The amount received, then where it goes.
class IncomeScreen extends ConsumerStatefulWidget implements Rises {
  const IncomeScreen({super.key});

  @override
  ConsumerState<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends ConsumerState<IncomeScreen> {
  int _income = 0;
  bool _forNextMonth = false;

  /// Where it comes from: the same as last time, unless told otherwise.
  late String? _source = lastSource(
    ref.read(snapshotProvider).value ?? BudgetSnapshot.empty,
  );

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

  /// The first day this income pays for, when it is not today.
  Day? _fundsFrom(BudgetSnapshot s) =>
      _forNextMonth ? nextBudgetMonth(_on, s.settings.startDay).start : null;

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
        fundsFrom: _fundsFrom(s),
        note: _source,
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
      Touch.saved();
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
      child: MilegoPage(
        key: ValueKey(draft == null),
        title: draft == null ? 'Argent reçu' : 'Répartir',
        isClosing: draft == null,
        bottom: draft == null
            ? BottomAction(
                label: 'Continuer',
                onPressed: _income > 0
                    ? () => _propose(s, forNextMonth: _forNextMonth)
                    : null,
              )
            : BottomAction(
                above: _Left(draft),
                label: 'Confirmer',
                onPressed: draft.excess == 0 && !_saving
                    ? () => _confirm(s, draft)
                    : null,
              ),
        children: draft == null
            ? [
                AmountField(
                  label: 'Montant reçu',
                  large: true,
                  autofocus: true,
                  initial: _income,
                  onChanged: (v) => setState(() => _income = v),
                ),
                const SizedBox(height: 24),
                Text(
                  "D'où vient cet argent ? (facultatif)",
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final source in incomeSources)
                      Choice(
                        source,
                        isSelected: source == _source,
                        onTap: () => setState(
                          () => _source = source == _source ? null : source,
                        ),
                      ),
                  ],
                ),
              ]
            : _shares(s, draft),
      ),
    );
  }

  List<Widget> _shares(BudgetSnapshot s, IncomeDraft draft) {
    final startDay = s.settings.startDay;
    final pockets = [
      for (final r in s.reserves) r.pocket,
      for (final e in s.envelopes) e.pocket,
      for (final p in s.activeProjects)
        if (p.isRunningOn(_fundsFrom(s) ?? _on)) p.pocket,
    ];
    return [
      if (canFundNextMonth(_on, startDay)) ...[
        Text(
          'Cet argent est pour quel mois ?',
          style: context.text.titleMedium,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (next, month) in [
              (false, budgetMonthOf(_on, startDay)),
              (true, nextBudgetMonth(_on, startDay)),
            ])
              Choice(
                _nameOf(month),
                isSelected: next == _forNextMonth,
                onTap: () => _propose(s, forNextMonth: next),
              ),
          ],
        ),
        const SizedBox(height: 20),
      ],
      Panel(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Column(
          spacing: 8,
          children: [
            for (final p in pockets)
              Row(
                children: [
                  if (!isLargeText(context)) ...[
                    PocketIcon(p, name: pocketName(s, p)),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: AmountField(
                      key: ValueKey((_proposal, p)),
                      label: pocketName(s, p),
                      isInset: true,
                      initial: draft.amounts[p] ?? 0,
                      onChanged: (v) =>
                          setState(() => _draft = _draft!.withAmount(p, v)),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    ];
  }
}

/// What is left to share, always in sight: it changes with each digit.
class _Left extends StatelessWidget {
  const _Left(this.draft);

  final IncomeDraft draft;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    if (draft.excess > 0) {
      return ErrorLine(
        style: text.titleMedium,
        child: Text('${formatFrancs(draft.excess)} en trop'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text('À répartir', style: text.titleMedium),
            Text(formatFrancs(draft.unallocatedAfter), style: text.titleLarge),
          ],
        ),
        if (draft.unallocatedAfter < 0)
          Text(
            'Ce revenu réduit le manque, sans le combler.',
            style: text.bodyMedium,
          ),
      ],
    );
  }
}

/// `mai`, or `25 avril au 24 mai` when months start on another day.
String _nameOf(Period month) => month.start.day == 1
    ? monthName(month.start.month)
    : '${formatDate(month.start, today: month.start)} au '
          '${formatDate(month.end, today: month.end)}';
