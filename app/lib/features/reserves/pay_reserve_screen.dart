import 'package:budget_engine/budget_engine.dart' show Reserve;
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

/// Asks for the real price. Pops with true once it is paid.
class PayReserveScreen extends ConsumerStatefulWidget {
  const PayReserveScreen(this.reserve, {super.key});

  final Reserve reserve;

  @override
  ConsumerState<PayReserveScreen> createState() => _PayReserveScreenState();
}

class _PayReserveScreenState extends ConsumerState<PayReserveScreen> {
  late int _paid = widget.reserve.target;
  bool _saving = false;

  Future<void> _pay() async {
    if (_saving) return;
    setState(() => _saving = true);
    final r = widget.reserve;
    final repository = ref.read(repositoryProvider);
    try {
      late final String operation;
      final saved = await trySaving(context, () async {
        operation = await repository.payReserve(
          r,
          amount: _paid,
          on: ref.read(todayProvider),
          newId: ref.read(newIdProvider),
        );
      });
      if (!mounted) return;
      if (!saved) {
        setState(() => _saving = false);
        return;
      }
      showUndo(
        context,
        '${r.name} : ${formatFrancs(_paid)} payés.',
        () => repository.revert(undo: [operation], reserve: r),
      );
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final r = widget.reserve;
    final missing = _paid - s.journal.balance(r.pocket);
    return Scaffold(
      appBar: AppBar(title: Text('Payer ${r.name}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AmountField(
              label: 'Prix payé',
              initial: _paid,
              onChanged: (v) => setState(() => _paid = v),
            ),
            if (missing > 0) ...[
              const SizedBox(height: 16),
              Text(
                'Il manque ${formatFrancs(missing)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: () => openScreen(
                  context,
                  MoveMoneyScreen(to: r.pocket, amount: missing),
                ),
                child: const Text('Compléter la réserve'),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: BottomAction(
        label: 'Enregistrer le paiement',
        onPressed: _paid > 0 && missing <= 0 && !_saving ? _pay : null,
      ),
    );
  }
}
