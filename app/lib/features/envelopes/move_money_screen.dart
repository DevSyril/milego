import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/bottom_action.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_dialog.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/names.dart';
import '../../data/providers.dart';
import '../entry/overspend.dart';
import '../project/project_view.dart';

/// Pops with the id of the recorded operation.
class MoveMoneyScreen extends ConsumerStatefulWidget implements Rises {
  const MoveMoneyScreen({this.from, this.to, this.amount, super.key});

  final Pocket? from;
  final Pocket? to;
  final int? amount;

  @override
  ConsumerState<MoveMoneyScreen> createState() => _MoveMoneyScreenState();
}

class _MoveMoneyScreenState extends ConsumerState<MoveMoneyScreen> {
  late Pocket? _from = widget.from;
  late Pocket? _to =
      widget.to ??
      (widget.from != null && widget.from != Pocket.unallocated
          ? Pocket.unallocated
          : null);
  late int _amount = widget.amount ?? 0;
  bool _saving = false;

  List<Pocket> _pockets(BudgetSnapshot s) => [
    Pocket.unallocated,
    for (final e in s.envelopes) e.pocket,
    for (final r in s.reserves) r.pocket,
    for (final p in s.projects) p.pocket,
  ];

  /// Null when the user goes back instead of answering.
  Future<bool?> _askRepayment(
    int withdrawn,
    String? project,
  ) => showDialog<bool>(
    context: context,
    builder: (context) => MilegoDialog(
      title: 'Est-ce un remboursement ?',
      content: Text(
        'Tu as pris ${formatFrancs(withdrawn)} dans ${project ?? 'ton projet'}. Un '
        'remboursement ne compte pas comme une nouvelle cotisation.',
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

  Future<void> _move(BudgetSnapshot s, Pocket from, Pocket to) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final today = ref.read(todayProvider);
      final project = s.projects.where((p) => p.pocket == to).firstOrNull;
      final open = project == null ? 0 : repayable(project, s.journal);
      var isRepayment = false;
      if (open > 0) {
        final answer = await _askRepayment(open, projectNameIn(s, to, today));
        if (answer == null || !mounted) return;
        isRepayment = answer;
      }
      final newId = ref.read(newIdProvider);
      final repaid = min(open, _amount);
      final movements = isRepayment
          ? repayProject(
              project: project!,
              from: from,
              amount: repaid,
              contribution: _amount - repaid,
              journal: s.journal,
              on: today,
              newId: newId,
            )
          : move(
              from: from,
              to: to,
              amount: _amount,
              journal: s.journal,
              on: today,
              newId: newId,
            );
      final repository = ref.read(repositoryProvider);
      final saved = await trySaving(
        context,
        () => repository.record(movements),
      );
      if (!saved || !mounted) return;
      Touch.saved();
      showUndo(
        context,
        '${formatFrancs(_amount)} : ${pocketName(s, from)} → '
        '${pocketName(s, to)}',
        () => repository.undoOperation(movements.first.operationId),
      );
      Navigator.pop(context, movements.first.operationId);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Warns when the amount includes money meant for later.
  String? _laterShare(BudgetSnapshot s, Pocket from, Day today) {
    final e = s.envelopes.where((e) => e.pocket == from).firstOrNull;
    if (e == null) return null;
    final int share = _amount - max(0, availableIn(s, e, today));
    if (share <= 0) return null;
    final when = e.period == EnvelopePeriod.week
        ? 'les semaines suivantes'
        : 'le mois suivant';
    return 'Dont ${formatFrancs(share)} prévus pour $when';
  }

  Widget _picker(
    BudgetSnapshot s,
    String label,
    List<Pocket> pockets,
    Pocket? value,
    ValueChanged<Pocket?> onChanged,
  ) => DropdownButtonFormField<Pocket>(
    // Rebuilt when the choices change: the field keeps its own state.
    key: ValueKey((label, value)),
    initialValue: pockets.contains(value) ? value : null,
    isExpanded: true,
    itemHeight: null,
    decoration: InputDecoration(
      labelText: label,
      fillColor: context.colors.ground,
    ),
    icon: const Icon(MilegoIcons.chevronDown, size: 20),
    borderRadius: BorderRadius.circular(Radii.choice),
    dropdownColor: context.colors.surface,
    style: context.text.titleMedium,
    items: [
      for (final p in pockets)
        DropdownMenuItem(
          value: p,
          child: Text(pocketName(s, p), overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (p) => setState(() => onChanged(p)),
  );

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final sources = [
      for (final p in _pockets(s))
        if (s.journal.balance(p) > 0) p,
    ];
    final from =
        _from ?? sources.where((p) => p != (_to ?? widget.to)).firstOrNull;
    final targets = [
      for (final p in _pockets(s))
        if (p != from &&
            (p.kind != PocketKind.project ||
                s.activeProjects.any(
                  (a) => a.pocket == p && a.isRunningOn(today),
                )))
          p,
    ];
    final to = _to == from ? null : _to;
    final held = from == null ? 0 : s.journal.balance(from);
    final tooMuch = from != null && _amount > held;
    final later = from == null ? null : _laterShare(s, from, today);
    final target = s.activeProjects.where((p) => p.pocket == to).firstOrNull;
    // Putting back withdrawn money is not a step ahead.
    final gain = target == null || repayable(target, s.journal) > 0
        ? null
        : projectGain(
            s,
            target,
            _amount,
            today,
            from: from ?? Pocket.unallocated,
          );
    final canMove =
        from != null && to != null && _amount > 0 && !tooMuch && !_saving;

    return MilegoPage(
      title: "Déplacer de l'argent",
      isClosing: true,
      bottom: BottomAction(
        label: 'Déplacer',
        onPressed: canMove ? () => _move(s, from, to) : null,
      ),
      children: [
        if (sources.isEmpty)
          const Text("Aucune poche n'a d'argent pour l'instant.")
        else ...[
          Panel(
            padding: const EdgeInsets.fromLTRB(0, 10, 10, 10),
            child: Row(
              children: [
                const SizedBox(width: 28, child: _Stitches()),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _picker(s, 'Depuis', sources, from, (p) => _from = p),
                      const SizedBox(height: 8),
                      _picker(s, 'Vers', targets, to, (p) => _to = p),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AmountField(
            label: 'Montant',
            large: true,
            initial: _amount,
            error: tooMuch
                ? 'Il y a ${formatFrancs(held)} dans ${pocketName(s, from)}'
                : null,
            onChanged: (v) => setState(() => _amount = v),
          ),
          if (later case final text? when !tooMuch) ...[
            const SizedBox(height: 12),
            Text(text, style: context.text.bodyLarge),
          ],
          if (gain != null && !tooMuch) ...[
            const SizedBox(height: 12),
            _ProjectLine(
              projectGainText(gain, name: projectNameIn(s, to, today)),
            ),
          ],
          if (from?.kind == PocketKind.project && _amount > 0 && !tooMuch) ...[
            const SizedBox(height: 12),
            _ProjectLine(
              projectDelayText(
                projectDelay(s, from!, _amount, today),
                name: projectNameIn(s, from, today),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// Three stitches from one pocket to the other.
class _Stitches extends StatelessWidget {
  const _Stitches();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 7,
      children: [
        for (var i = 0; i < 3; i++)
          SizedBox(
            width: 4,
            height: 11,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.action,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    ),
  );
}

/// What it changes for the project.
class _ProjectLine extends StatelessWidget {
  const _ProjectLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox.square(
        dimension: 12,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.clasp,
            shape: BoxShape.circle,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: context.text.bodyLarge)),
    ],
  );
}
