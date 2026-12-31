import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_dialog.dart';
import '../../core/milego_icons.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/launcher.dart';
import '../../data/media_files.dart';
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
    final media = ref.read(mediaFilesProvider);
    final picker = ref.read(mediaPickerProvider);
    final file = await ref.read(databaseFileProvider.future);
    if (!context.mounted) return;
    final deleted = await trySaving(context, () async {
      deleteSetAsideDatabases(file);
      await repository.deleteEverything();
      await media.sweep(const {});
      await picker.clean();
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
    const gap = SizedBox(height: 16);
    void open(Widget screen) => openScreen(context, screen);
    return MilegoPage(
      title: 'Réglages',
      children: [
        ListCard(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
              child: DropdownButtonFormField<int>(
                initialValue: s.settings.startDay,
                isExpanded: true,
                itemHeight: null,
                icon: const Icon(MilegoIcons.chevronDown, size: 20),
                borderRadius: BorderRadius.circular(Radii.choice),
                dropdownColor: context.colors.surface,
                style: context.text.titleMedium,
                decoration: InputDecoration(
                  labelText: 'Début du mois',
                  helperText: 'Le jour où tu reçois ton salaire, par exemple.',
                  fillColor: context.colors.ground,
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
            ),
            ListRow.action(
              icon: MilegoIcons.scale,
              label: 'Faire le point',
              onTap: () => open(const CheckupScreen()),
            ),
          ],
        ),
        gap,
        const _LockOption(),
        gap,
        ListCard(
          children: [
            ListRow.action(
              icon: MilegoIcons.upload,
              label: 'Sauvegarder mon budget',
              subtitle: Text(switch (s.settings.exportedOn) {
                null => "Aucune sauvegarde pour l'instant.",
                final day =>
                  'Dernière sauvegarde : ${formatDay(day, today: today)}.',
              }),
              onTap: () => open(const ExportScreen()),
            ),
            ListRow.action(
              icon: MilegoIcons.download,
              label: 'Importer une sauvegarde',
              onTap: () => open(const ImportScreen()),
            ),
          ],
        ),
        gap,
        ListCard(
          children: [
            ListRow.action(
              icon: MilegoIcons.chartNoAxesColumn,
              label: 'Mes statistiques',
              onTap: () => open(const StatsScreen()),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              MilegoIcons.shieldCheck,
              size: 22,
              color: context.colors.action,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Tes données restent sur ce téléphone, chiffrées. Personne '
                "d'autre n'y a accès.",
                style: context.text.bodyMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        ListCard(
          children: [
            ListRow.action(
              icon: MilegoIcons.trash2,
              label: 'Tout supprimer',
              isDanger: true,
              onTap: () => _deleteAll(context, ref),
            ),
          ],
        ),
      ],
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
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(Radii.card),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        secondary: isLargeText(context)
            ? null
            : Icon(MilegoIcons.lock, size: 22, color: context.colors.ink),
        title: const Text("Verrouiller l'appli"),
        subtitle: Text(
          canLock || isOn
              ? "Avec l'empreinte, le visage ou le code de ton téléphone."
              : "Active d'abord un verrou dans les réglages de ton téléphone.",
        ),
        value: isOn,
        onChanged: canLock || isOn ? (v) => _set(context, ref, v) : null,
      ),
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
  Widget build(BuildContext context) => MilegoDialog(
    title: 'Supprimer ton budget ?',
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
          style: context.text.titleMedium,
          decoration: InputDecoration(
            labelText: 'Écris $_word',
            fillColor: context.colors.ground,
          ),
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
        style: dangerButtonStyle(context.colors),
        onPressed: _matches ? () => Navigator.pop(context, true) : null,
        child: const Text('Supprimer mes données', textAlign: TextAlign.center),
      ),
    ],
  );
}
