import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../data/launcher.dart';
import '../../data/providers.dart';
import '../../lock/authenticator.dart';
import '../../lock/lock_gate.dart';
import '../backup/export_screen.dart';
import '../backup/import_screen.dart';
import '../checkup/checkup_screen.dart';
import '../stats/stats_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _DeleteDialog(),
    );
    if (confirmed != true) return;
    final repository = ref.read(repositoryProvider);
    final file = await ref.read(databaseFileProvider.future);
    if (!context.mounted) return;
    final deleted = await trySaving(context, () async {
      deleteSetAsideDatabases(file);
      await repository.deleteEverything();
    });
    if (deleted && context.mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int>(
              initialValue: s.settings.startDay,
              isExpanded: true,
              itemHeight: null,
              decoration: const InputDecoration(
                labelText: 'Début du mois',
                helperText: 'Le jour où tu reçois ton salaire, par exemple.',
                helperMaxLines: 3,
                border: OutlineInputBorder(),
              ),
              items: [
                for (var day = 1; day <= 31; day++)
                  DropdownMenuItem(
                    value: day,
                    child: Text(day == 1 ? 'Le 1er' : 'Le $day'),
                  ),
              ],
              onChanged: (day) {
                final repository = ref.read(repositoryProvider);
                trySaving(context, () => repository.setStartDay(day!));
              },
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => openScreen(context, const CheckupScreen()),
              child: const Text('Faire le point'),
            ),
            const SizedBox(height: 24),
            const _LockOption(),
            const SizedBox(height: 24),
            Text(switch (s.settings.exportedOn) {
              null => "Aucune sauvegarde pour l'instant.",
              final day =>
                'Dernière sauvegarde : ${formatDay(day, today: today)}.',
            }),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => openScreen(context, const ExportScreen()),
              child: const Text('Sauvegarder mon budget'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => openScreen(context, const ImportScreen()),
              child: const Text('Importer une sauvegarde'),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => openScreen(context, const StatsScreen()),
              child: const Text('Mes statistiques'),
            ),
            const SizedBox(height: 32),
            const Text(
              'Tes données restent sur ce téléphone, chiffrées. Personne '
              "d'autre n'y a accès.",
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _deleteAll(context, ref),
              child: const Text('Tout supprimer'),
            ),
          ],
        ),
      ),
    );
  }
}

final _phoneLockProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(authenticatorProvider).hasPhoneLock(),
);

class _LockOption extends ConsumerWidget {
  const _LockOption();

  Future<void> _set(BuildContext context, WidgetRef ref, bool isOn) async {
    final repository = ref.read(repositoryProvider);
    // Asked first: a lock that does not open would hide the budget.
    if (isOn &&
        await ref.read(lockProvider.notifier).ask() != AuthResult.success) {
      return;
    }
    if (!context.mounted) return;
    await trySaving(context, () => repository.setLocked(isOn));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOn = ref.watch(
      snapshotProvider.select((s) => s.value?.settings.isLocked ?? false),
    );
    final canLock = ref.watch(_phoneLockProvider).value ?? false;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text("Verrouiller l'appli"),
      subtitle: Text(
        canLock || isOn
            ? "Avec l'empreinte, le visage ou le code de ton téléphone."
            : "Active d'abord un verrou dans les réglages de ton téléphone.",
      ),
      value: isOn,
      onChanged: canLock || isOn ? (v) => _set(context, ref, v) : null,
    );
  }
}

class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog();

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  static const _word = 'SUPPRIMER';
  bool _matches = false;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Supprimer ton budget ?'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          "Enveloppes, projet et historique disparaissent de ce téléphone. "
          'Personne ne peut les retrouver.',
        ),
        const SizedBox(height: 16),
        TextField(
          autocorrect: false,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(labelText: 'Écris $_word'),
          onChanged: (v) => setState(() => _matches = v.trim() == _word),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: _matches ? () => Navigator.pop(context, true) : null,
        child: const Text('Supprimer mes données'),
      ),
    ],
  );
}
