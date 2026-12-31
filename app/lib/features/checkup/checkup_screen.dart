import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/bottom_action.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/names.dart';
import '../../data/providers.dart';
import '../entry/overspend.dart';
import '../project/project_view.dart';
import 'checkup_view.dart';

/// Asks for the real money first, without showing what the app expects.
class CheckupScreen extends ConsumerStatefulWidget {
  const CheckupScreen({super.key});

  @override
  ConsumerState<CheckupScreen> createState() => _CheckupScreenState();
}

class _CheckupScreenState extends ConsumerState<CheckupScreen> {
  /// Null until something is typed: 0 is a real answer.
  int? _actual;
  CheckupDraft? _draft;
  bool _choosesPockets = false;

  /// Whether the budget changed while the user was reading.
  bool _hasChanged = false;
  bool _saving = false;

  Future<void> _compare() async {
    final s = await ref.read(repositoryProvider).load();
    if (!mounted) return;
    setState(() {
      _choosesPockets = false;
      _hasChanged = false;
      _draft = CheckupDraft.of(s, _actual!, ref.read(todayProvider));
    });
  }

  Future<void> _record(CheckupDraft draft) async {
    if (_saving) return;
    setState(() => _saving = true);
    final repository = ref.read(repositoryProvider);
    final today = ref.read(todayProvider);
    try {
      final s = await repository.load();
      if (!mounted) return;
      final current = CheckupDraft.of(s, draft.actual, today);
      if (draft.isOutdatedBy(current)) {
        setState(() {
          _draft = current.withDrawsOf(draft);
          _choosesPockets = false;
          _hasChanged = true;
        });
        return;
      }
      final movements = reconcile(
        actual: draft.actual,
        journal: s.journal,
        draws: draft.draws,
        on: today,
        newId: ref.read(newIdProvider),
      );
      final saved = await trySaving(
        context,
        () => repository.reconcileBudget(movements, today),
      );
      if (!saved || !mounted) return;
      if (movements.isNotEmpty) {
        showUndo(
          context,
          'Ton budget est à jour.',
          () => repository.undoOperation(movements.first.operationId),
        );
      }
      Touch.saved();
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = _draft;
    if (draft == null) {
      return MilegoPage(
        title: 'Faire le point',
        bottom: BottomAction(
          label: 'Continuer',
          onPressed: _actual == null ? null : _compare,
        ),
        children: [
          Text(
            'Compte tes espèces, ton Mobile Money et ta banque, avec '
            "l'argent de ton projet et de tes réserves.",
            style: context.text.bodyLarge!.copyWith(
              color: context.colors.softInk,
            ),
          ),
          const SizedBox(height: 28),
          AmountField(
            label: 'Argent que tu as vraiment',
            large: true,
            autofocus: true,
            initial: _actual ?? 0,
            onChanged: (v) => setState(() => _actual = v),
          ),
        ],
      );
    }

    final needsMore = draft.missingAfterDraws > 0;
    return PopScope(
      canPop: _saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _draft = null);
      },
      child: MilegoPage(
        key: const ValueKey('result'),
        title: 'Faire le point',
        bottom: BottomAction(
          label: draft.gap == 0 ? 'Terminer' : 'Confirmer',
          onPressed: draft.isValid && !needsMore && !_saving
              ? () => _record(draft)
              : null,
          secondaryLabel: needsMore ? 'Couvrir plus tard' : null,
          onSecondary: draft.isValid && !_saving ? () => _record(draft) : null,
        ),
        children: [
          if (_hasChanged) ...[
            ErrorLine(
              child: Text(
                'Ton budget a changé entre-temps. Vérifie avant de '
                'continuer.',
              ),
            ),
            const SizedBox(height: 16),
          ],
          ..._result(draft),
        ],
      ),
    );
  }

  List<Widget> _result(CheckupDraft draft) {
    final text = context.text;
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final expected = Text(
      "L'appli comptait ${formatFrancs(draft.actual - draft.gap)}.",
      style: text.bodyLarge,
    );
    if (draft.gap == 0) {
      return [Text('Tout est juste', style: text.headlineSmall), expected];
    }
    if (draft.gap > 0) {
      return [
        Text('${formatFrancs(draft.gap)} retrouvés', style: text.headlineSmall),
        expected,
        const SizedBox(height: 16),
        Text(
          'Ils vont dans À répartir : ${formatFrancs(draft.unallocatedAfter)}.',
          style: text.bodyLarge,
        ),
      ];
    }
    final needsMore = draft.missingAfterDraws > 0;
    return [
      Text(
        '${formatFrancs(-draft.gap)} de dépenses non notées',
        style: text.headlineSmall,
      ),
      expected,
      const SizedBox(height: 16),
      Text(
        'À répartir passe de ${formatFrancs(draft.unallocated)} à '
        '${formatFrancs(draft.unallocatedAfter)}.',
        style: text.bodyLarge,
      ),
      const SizedBox(height: 8),
      if (needsMore)
        Text(
          'Il manque encore ${formatFrancs(draft.missingAfterDraws)}. Où les '
          'prendre ?',
          style: text.titleMedium,
        ),
      if (draft.excess > 0)
        ErrorLine(
          style: text.titleMedium,
          child: Text('${formatFrancs(draft.excess)} en trop'),
        ),
      if (draft.available.isNotEmpty)
        // Stays open while the user types, even once nothing is missing.
        if (_choosesPockets || needsMore || draft.draws.isNotEmpty)
          for (final MapEntry(key: pocket, value: held)
              in draft.available.entries) ...[
            const SizedBox(height: 12),
            AmountField(
              key: ValueKey((pocket, _hasChanged)),
              label: pocketName(s, pocket),
              initial: draft.draws[pocket] ?? 0,
              error: draft.isTooMuch(pocket)
                  ? 'Il y a ${formatFrancs(held)}'
                  : null,
              onChanged: (v) => setState(() {
                _choosesPockets = true;
                _draft = draft.withDraw(pocket, v);
              }),
            ),
            if (draft.draws[pocket] case final amount?
                when pocket.kind == PocketKind.project &&
                    !draft.isTooMuch(pocket))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  projectDelayText(
                    projectDelay(s, pocket, amount, today),
                    name: projectNameIn(s, pocket, today),
                  ),
                  style: text.bodyMedium,
                ),
              ),
          ]
        else
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _choosesPockets = true),
              child: const Text('Prendre ailleurs'),
            ),
          ),
    ];
  }
}
