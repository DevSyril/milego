import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../../reminders/reminder_plan.dart';
import '../coach/coach_card.dart';
import 'export_screen.dart';

/// Proposes a backup every month.
class BackupCard extends ConsumerWidget {
  const BackupCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value;
    final today = ref.watch(todayProvider);
    if (s == null || today < backupDueOn(s, today)) {
      return const SizedBox.shrink();
    }
    return CoachPanel(
      isReminder: true,
      title: 'Sauvegarder ton budget',
      text: 'Si tu perds ton téléphone, une sauvegarde te rend tout.',
      actions: [
        TextButton(
          onPressed: () {
            final repository = ref.read(repositoryProvider);
            trySaving(context, () => repository.postponeBackup(today));
          },
          child: const Text('Plus tard'),
        ),
        OutlinedButton(
          onPressed: () => openScreen(context, const ExportScreen()),
          child: const Text('Sauvegarder'),
        ),
      ],
    );
  }
}
