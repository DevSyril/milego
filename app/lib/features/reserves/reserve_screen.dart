import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../envelopes/archive_pocket.dart';
import '../envelopes/move_money_screen.dart';
import 'pay_reserve_screen.dart';
import 'reserve_form.dart';
import 'reserve_view.dart';

class ReserveScreen extends ConsumerWidget {
  const ReserveScreen(this.reserveId, {super.key});

  final String reserveId;

  Future<void> _remove(BuildContext context, WidgetRef ref, Reserve r) async {
    final repository = ref.read(repositoryProvider);
    final removed = await archivePocket(
      context,
      ref,
      pocket: r.pocket,
      name: r.name,
      title: 'Supprimer ${r.name} ?',
      consequence: "Ses paiements restent dans l'historique.",
      action: 'Supprimer la réserve',
      notDone: "elle n'est pas supprimée",
      archive: () => repository.archiveReserve(r.id),
    );
    if (removed && context.mounted) Navigator.pop(context);
  }

  Future<void> _pay(BuildContext context, Reserve r) async {
    final paid = await openScreen<bool>(context, PayReserveScreen(r));
    // A reserve that does not repeat is over.
    if (paid == true && r.repeat == Repeat.none && context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final r = s.reserves.where((r) => r.id == reserveId).firstOrNull;
    if (r == null) return const Scaffold();
    final line = reserveLineOf(s, r, today);
    final text = Theme.of(context).textTheme;
    const gap = SizedBox(height: 12);

    return Scaffold(
      appBar: AppBar(title: Text(r.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              line.saved < 0 ? 'Il manque' : 'Mis de côté',
              style: text.bodyLarge,
            ),
            Text(formatFrancs(line.saved.abs()), style: text.displaySmall),
            Text('sur ${formatFrancs(r.target)}', style: text.bodyLarge),
            const SizedBox(height: 8),
            Text(
              line.isPast
                  ? 'Échéance passée : ${formatDate(r.due, today: today)}'
                  : 'Échéance : ${formatDate(r.due, today: today)}',
              style: text.bodyLarge,
            ),
            if (line.isComplete)
              Text('Prête', style: text.titleMedium)
            else if (line.due > 0)
              Text(
                'Encore ${formatFrancs(line.due)} à mettre ce mois-ci',
                style: text.bodyLarge,
              )
            else
              Text('La part de ce mois-ci y est', style: text.bodyLarge),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: line.saved > 0 ? () => _pay(context, r) : null,
              child: const Text('Payer'),
            ),
            gap,
            FilledButton.tonal(
              onPressed: () => openScreen(
                context,
                MoveMoneyScreen(to: r.pocket, amount: line.due),
              ),
              child: const Text("Ajouter de l'argent"),
            ),
            gap,
            OutlinedButton(
              onPressed: line.saved > 0
                  ? () => openScreen(context, MoveMoneyScreen(from: r.pocket))
                  : null,
              child: const Text("Déplacer de l'argent"),
            ),
            gap,
            OutlinedButton(
              onPressed: () => openScreen(context, ReserveForm(editing: r)),
              child: const Text('Modifier'),
            ),
            gap,
            TextButton(
              onPressed: () => _remove(context, ref, r),
              child: const Text('Supprimer'),
            ),
          ],
        ),
      ),
    );
  }
}
