import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/dates.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/progress_line.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../envelopes/archive_pocket.dart';
import '../envelopes/large_envelope.dart';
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

    return MilegoPage(
      title: r.name,
      children: [
        LargeEnvelope(
          art: Art.reserve,
          isEmpty: line.saved == 0,
          label: line.saved < 0
              ? ErrorLine(
                  style: context.text.bodyMedium,
                  child: const Text('Il manque'),
                )
              : const Text('Mis de côté'),
          amount: formatFrancs(line.saved.abs()),
          children: [
            Text('sur ${formatFrancs(r.target)}'),
            const SizedBox(height: 10),
            ProgressLine(line.saved / r.target),
            const SizedBox(height: 10),
            Text(
              line.isPast
                  ? 'Échéance passée : ${formatDate(r.due, today: today)}'
                  : 'Échéance : ${formatDate(r.due, today: today)}',
            ),
            if (line.isComplete)
              Row(
                children: [
                  Icon(
                    MilegoIcons.circleCheck,
                    size: 20,
                    color: context.colors.action,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text('Prête', style: context.text.titleMedium),
                  ),
                ],
              )
            else if (line.due > 0)
              Text('Encore ${formatFrancs(line.due)} à mettre ce mois-ci')
            else
              const Text('La part de ce mois-ci y est'),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: line.saved > 0 ? () => _pay(context, r) : null,
          child: const Text('Payer'),
        ),
        const SizedBox(height: 16),
        ListCard(
          children: [
            ListRow.action(
              icon: MilegoIcons.plus,
              label: "Ajouter de l'argent",
              onTap: () => openScreen(
                context,
                MoveMoneyScreen(to: r.pocket, amount: line.due),
              ),
            ),
            ListRow.action(
              icon: MilegoIcons.arrowLeftRight,
              label: "Déplacer de l'argent",
              onTap: line.saved > 0
                  ? () => openScreen(context, MoveMoneyScreen(from: r.pocket))
                  : null,
            ),
            ListRow.action(
              icon: MilegoIcons.pencil,
              label: 'Modifier',
              onTap: () => openScreen(context, ReserveForm(editing: r)),
            ),
            ListRow.action(
              icon: MilegoIcons.trash2,
              label: 'Supprimer',
              isDanger: true,
              onTap: () => _remove(context, ref, r),
            ),
          ],
        ),
      ],
    );
  }
}
