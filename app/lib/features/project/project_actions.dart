import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/milego_dialog.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import 'project_form.dart';

/// Opens the form of a new project, once there is room for it.
Future<void> startProject(
  BuildContext context,
  WidgetRef ref,
  BudgetSnapshot s,
) async {
  if (!await _makeRoom(context, ref, s) || !context.mounted) return;
  await openScreen<void>(context, const ProjectForm());
}

Future<void> resumeProject(
  BuildContext context,
  WidgetRef ref,
  Project p,
) async {
  final repository = ref.read(repositoryProvider);
  final today = ref.read(todayProvider);
  final s = await repository.load();
  if (!context.mounted) return;
  if (!await _makeRoom(context, ref, s) || !context.mounted) return;
  await trySaving(
    context,
    () => repository.saveProject(
      p.copyWith(status: ProjectStatus.active, resumedOn: today),
    ),
  );
}

/// True when one more project can be active, if needed after a pause that the
/// user chose.
Future<bool> _makeRoom(
  BuildContext context,
  WidgetRef ref,
  BudgetSnapshot s,
) async {
  final active = s.activeProjects;
  if (active.length < maxActiveProjects) return true;
  final chosen = await showDialog<Project>(
    context: context,
    builder: (context) => MilegoDialog(
      title: 'Déjà $maxActiveProjects projets actifs',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Mets-en un en pause pour faire de la place. Son argent ne bouge '
            'pas.',
          ),
          const SizedBox(height: 16),
          for (final p in active)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, p),
                child: Text(
                  'Mettre ${p.name} en pause',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
      ],
    ),
  );
  if (chosen == null || !context.mounted) return false;
  final repository = ref.read(repositoryProvider);
  return trySaving(
    context,
    () => repository.saveProject(chosen.copyWith(status: ProjectStatus.paused)),
  );
}
