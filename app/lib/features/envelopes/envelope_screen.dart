import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/providers.dart';
import '../entry/overspend.dart';
import '../entry/overspend_sheet.dart';
import 'envelope_form.dart';
import 'move_money_screen.dart';

class EnvelopeScreen extends ConsumerWidget {
  const EnvelopeScreen(this.envelopeId, {super.key});

  final String envelopeId;

  /// Only an empty envelope can be archived: its money finds a place first.
  Future<void> _archive(BuildContext context, WidgetRef ref, Envelope e) async {
    final repository = ref.read(repositoryProvider);
    final today = ref.read(todayProvider);
    var s = await repository.load();
    if (!context.mounted) return;
    if (missingIn(s, e, today) > 0) {
      await showOverspendSheet(context, e);
      s = await repository.load();
    }
    final left = s.journal.balance(e.pocket);
    if (left < 0 || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text('Archiver ${e.name} ?'),
        content: Text(
          left > 0
              ? "Il y reste ${formatFrancs(left)}. Choisis d'abord où va cet "
                    'argent.'
              : "Elle disparaît de l'accueil. Ses dépenses restent dans "
                    "l'historique.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              left > 0
                  ? 'Déplacer ${formatFrancs(left)}'
                  : "Archiver l'enveloppe",
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    if (left > 0) {
      final moved = await openScreen<String>(
        context,
        MoveMoneyScreen(from: e.pocket, amount: left),
      );
      if (moved == null) return;
      final rest = (await repository.load()).journal.balance(e.pocket);
      if (rest != 0) {
        if (!context.mounted) return;
        showUndo(
          context,
          "Il reste ${formatFrancs(rest)} dans ${e.name}, elle n'est pas "
          'archivée.',
          () => repository.undoOperation(moved),
        );
        return;
      }
    }
    if (!context.mounted) return;
    final saved = await trySaving(
      context,
      () => repository.archiveEnvelope(e.id),
    );
    if (saved && context.mounted) Navigator.pop(context);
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
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(e.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              available < 0
                  ? 'Il manque'
                  : weekly
                  ? 'Disponible cette semaine'
                  : 'Disponible ce mois-ci',
              style: text.bodyLarge,
            ),
            Text(formatFrancs(available.abs()), style: text.displaySmall),
            const SizedBox(height: 8),
            if (pace > 0)
              Text('${formatFrancs(pace)} par jour', style: text.bodyLarge),
            Text(
              '${formatFrancs(spent)} dépensés '
              '${weekly ? 'cette semaine' : 'ce mois-ci'}',
              style: text.bodyLarge,
            ),
            if (available >= 0 && balance > available)
              Text(
                "${formatFrancs(balance)} dans l'enveloppe, en comptant la suite",
                style: text.bodyLarge,
              ),
            const SizedBox(height: 24),
            if (available < 0) ...[
              FilledButton(
                onPressed: () => showOverspendSheet(context, e),
                child: const Text('Couvrir le manque'),
              ),
              const SizedBox(height: 12),
            ],
            FilledButton.tonal(
              onPressed: () =>
                  openScreen(context, MoveMoneyScreen(to: e.pocket)),
              child: const Text("Ajouter de l'argent"),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: balance > 0
                  ? () => openScreen(context, MoveMoneyScreen(from: e.pocket))
                  : null,
              child: const Text("Déplacer de l'argent"),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => openScreen(context, EnvelopeForm(editing: e)),
              child: const Text('Modifier'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => _archive(context, ref, e),
              child: const Text('Archiver'),
            ),
          ],
        ),
      ),
    );
  }
}
