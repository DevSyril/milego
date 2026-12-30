import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/layout.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../entry/overspend.dart';
import '../entry/overspend_sheet.dart';
import 'archive_pocket.dart';
import 'envelope_form.dart';
import 'large_envelope.dart';
import 'move_money_screen.dart';

class EnvelopeScreen extends ConsumerWidget {
  const EnvelopeScreen(this.envelopeId, {super.key});

  final String envelopeId;

  Future<void> _archive(BuildContext context, WidgetRef ref, Envelope e) async {
    final repository = ref.read(repositoryProvider);
    final today = ref.read(todayProvider);
    if (missingIn(await repository.load(), e, today) > 0) {
      if (!context.mounted) return;
      await showOverspendSheet(context, e);
      if (missingIn(await repository.load(), e, today) > 0) return;
    }
    if (!context.mounted) return;
    final archived = await archivePocket(
      context,
      ref,
      pocket: e.pocket,
      name: e.name,
      title: 'Archiver ${e.name} ?',
      consequence:
          "Elle disparaît de l'accueil. Ses dépenses restent dans "
          "l'historique.",
      action: "Archiver l'enveloppe",
      notDone: "elle n'est pas archivée",
      archive: () => repository.archiveEnvelope(e.id),
    );
    if (archived && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final e = s.envelopes.where((e) => e.id == envelopeId).firstOrNull;
    if (e == null) return const Scaffold();
    final startDay = s.settings.startDay;
    final available = availableIn(s, e, today);
    final pace = dailyPace(e, available, today, startDay) ?? 0;
    final spent = s.journal.spent(e.pocket, e.periodOf(today, startDay));
    final balance = s.journal.balance(e.pocket);
    final weekly = e.period == EnvelopePeriod.week;

    final add = MoveMoneyScreen(to: e.pocket);
    return MilegoPage(
      title: e.name,
      children: [
        LargeEnvelope(
          art: artOf(e.name),
          isEmpty: available == 0,
          label: available < 0
              ? ErrorLine(
                  style: context.text.bodyMedium,
                  child: const Text('Il manque'),
                )
              : Text(
                  weekly ? 'Disponible cette semaine' : 'Disponible ce mois-ci',
                ),
          amount: formatFrancs(available.abs()),
          children: [
            if (pace > 0) Text('${formatFrancs(pace)} par jour'),
            Text(
              '${formatFrancs(spent)} dépensés '
              '${weekly ? 'cette semaine' : 'ce mois-ci'}',
            ),
            if (available >= 0 && balance > available)
              Text(
                "${formatFrancs(balance)} dans l'enveloppe, en comptant la suite",
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (available < 0)
          FilledButton(
            onPressed: () => showOverspendSheet(context, e),
            child: const Text('Couvrir le manque', textAlign: TextAlign.center),
          )
        else
          FilledButton(
            onPressed: () => openScreen(context, add),
            child: const Text(
              "Ajouter de l'argent",
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 16),
        ListCard(
          children: [
            if (available < 0)
              ListRow.action(
                icon: MilegoIcons.plus,
                label: "Ajouter de l'argent",
                onTap: () => openScreen(context, add),
              ),
            ListRow.action(
              icon: MilegoIcons.arrowLeftRight,
              label: "Déplacer de l'argent",
              onTap: balance > 0
                  ? () => openScreen(context, MoveMoneyScreen(from: e.pocket))
                  : null,
            ),
            ListRow.action(
              icon: MilegoIcons.pencil,
              label: 'Modifier',
              onTap: () => openScreen(context, EnvelopeForm(editing: e)),
            ),
            ListRow.action(
              icon: MilegoIcons.archive,
              label: 'Archiver',
              isDanger: true,
              onTap: () => _archive(context, ref, e),
            ),
          ],
        ),
      ],
    );
  }
}
