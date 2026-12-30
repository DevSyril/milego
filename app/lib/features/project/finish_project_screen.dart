import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/bottom_action.dart';
import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/providers.dart';
import '../envelopes/move_money_screen.dart';

/// Asks what the project really cost, then closes it.
class FinishProjectScreen extends ConsumerStatefulWidget {
  const FinishProjectScreen(this.project, {super.key});

  final Project project;

  @override
  ConsumerState<FinishProjectScreen> createState() =>
      _FinishProjectScreenState();
}

class _FinishProjectScreenState extends ConsumerState<FinishProjectScreen> {
  late int _paid = min(
    widget.project.target,
    max(0, ref.read(snapshotProvider).value?.journal.balance(_pocket) ?? 0),
  );
  bool _saving = false;

  Pocket get _pocket => widget.project.pocket;

  Future<void> _finish(BudgetSnapshot s) async {
    if (_saving) return;
    setState(() => _saving = true);
    final p = widget.project;
    final repository = ref.read(repositoryProvider);
    try {
      final movements = finishProject(
        project: p,
        paid: _paid,
        journal: s.journal,
        on: ref.read(todayProvider),
        newId: ref.read(newIdProvider),
      );
      final saved = await trySaving(
        context,
        () => repository.closeProject(
          p.copyWith(status: ProjectStatus.completed),
          movements,
        ),
      );
      if (!mounted) return;
      if (!saved) {
        setState(() => _saving = false);
        return;
      }
      showUndo(
        context,
        '${p.name} : projet terminé. Bravo !',
        () => repository.revert(
          undo: [if (movements.isNotEmpty) movements.first.operationId],
          project: p,
        ),
      );
      Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final held = s.journal.balance(_pocket);
    final left = held - _paid;
    return Scaffold(
      appBar: AppBar(title: Text('Terminer ${widget.project.name}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AmountField(
              label: 'Prix payé',
              initial: _paid,
              error: left < 0
                  ? 'Il y a ${formatFrancs(held)} dans ${widget.project.name}'
                  : null,
              onChanged: (v) => setState(() => _paid = v),
            ),
            if (left < 0 && s.activeProject?.id == widget.project.id) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => openScreen(
                  context,
                  MoveMoneyScreen(to: _pocket, amount: -left),
                ),
                child: const Text('Compléter le projet'),
              ),
            ],
            if (left > 0) ...[
              const SizedBox(height: 16),
              Text(
                '${formatFrancs(left)} reviendront dans À répartir.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: BottomAction(
        label: 'Terminer',
        onPressed: left >= 0 && !_saving ? () => _finish(s) : null,
      ),
    );
  }
}
