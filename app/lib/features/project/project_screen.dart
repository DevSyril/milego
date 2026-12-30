import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../envelopes/archive_pocket.dart';
import '../envelopes/move_money_screen.dart';
import 'finish_project_screen.dart';
import 'project_form.dart';
import 'project_tile.dart';
import 'project_view.dart';

class ProjectScreen extends ConsumerWidget {
  const ProjectScreen({super.key});

  Future<void> _archive(BuildContext context, WidgetRef ref, Project p) {
    final repository = ref.read(repositoryProvider);
    return archivePocket(
      context,
      ref,
      pocket: p.pocket,
      project: p,
      name: p.name,
      title: 'Archiver ${p.name} ?',
      consequence:
          "Tu pourras créer un autre projet. L'historique garde celui-ci.",
      action: 'Archiver le projet',
      notDone: "il n'est pas archivé",
      archive: () => repository.closeProject(
        p.copyWith(status: ProjectStatus.archived),
        const [],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final view = projectViewOf(s, today);
    return Scaffold(
      appBar: AppBar(title: const Text('Projet')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: view == null
              ? [
                  const Text(
                    'Une moto, un terrain, des études : dis ce que tu veux '
                    'réunir, et vois la date se rapprocher.',
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => openScreen(context, const ProjectForm()),
                    child: const Text('Créer un projet'),
                  ),
                ]
              : _project(context, ref, view, today),
        ),
      ),
    );
  }

  List<Widget> _project(
    BuildContext context,
    WidgetRef ref,
    ProjectView view,
    Day today,
  ) {
    final p = view.project;
    final text = Theme.of(context).textTheme;
    void save(Project changed) {
      final repository = ref.read(repositoryProvider);
      trySaving(context, () => repository.saveProject(changed));
    }

    const gap = SizedBox(height: 12);
    return [
      ProjectTile(view.card, today),
      gap,
      if (view.rateText case final rate?) Text(rate, style: text.bodyLarge),
      if (view.card.saved < 0)
        Text(
          'Il manque ${formatFrancs(-view.card.saved)} dans ce projet',
          style: text.bodyLarge,
        )
      else if (view.remaining > 0)
        Text(
          'Encore ${formatFrancs(view.remaining)} à réunir',
          style: text.bodyLarge,
        ),
      const SizedBox(height: 16),
      if (p.isActive) ...[
        FilledButton(
          onPressed: () => openScreen(context, MoveMoneyScreen(to: p.pocket)),
          child: const Text('Cotiser'),
        ),
        gap,
      ] else ...[
        FilledButton(
          onPressed: () =>
              save(p.copyWith(status: ProjectStatus.active, resumedOn: today)),
          child: const Text('Reprendre'),
        ),
        gap,
      ],
      OutlinedButton(
        onPressed: () => openScreen(context, ProjectForm(editing: p)),
        child: const Text('Ajuster le projet'),
      ),
      if (view.milestones.isNotEmpty) ...[
        const SizedBox(height: 20),
        Text('Paliers', style: text.titleMedium),
        for (final m in view.milestones)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              m.isReached ? Icons.check_circle : Icons.circle_outlined,
              semanticLabel: m.isReached ? 'Atteint' : 'À venir',
            ),
            title: Text(m.name),
            subtitle: Text(
              [
                formatFrancs(m.amount),
                if (m.isReached)
                  'atteint'
                else if (m.arrival case final day?)
                  'vers le ${formatDate(day, today: today)}',
              ].join(' · '),
            ),
          ),
      ],
      if (view.recent.isNotEmpty) ...[
        const SizedBox(height: 20),
        Text('Derniers mouvements', style: text.titleMedium),
        for (final c in view.recent)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(formatDay(c.date, today: today), style: text.bodyLarge),
                Text(
                  '${c.amount > 0 ? '+' : ''}${formatFrancs(c.amount)}',
                  style: text.titleMedium,
                ),
              ],
            ),
          ),
      ],
      const SizedBox(height: 20),
      OutlinedButton(
        onPressed: view.card.saved > 0
            ? () => openScreen(context, MoveMoneyScreen(from: p.pocket))
            : null,
        child: const Text("Retirer de l'argent"),
      ),
      gap,
      if (p.isActive) ...[
        OutlinedButton(
          onPressed: () => save(p.copyWith(status: ProjectStatus.paused)),
          child: const Text('Mettre en pause'),
        ),
        gap,
      ],
      OutlinedButton(
        onPressed: view.card.saved >= 0
            ? () => openScreen(context, FinishProjectScreen(p))
            : null,
        child: const Text('Terminer le projet'),
      ),
      gap,
      TextButton(
        onPressed: () => _archive(context, ref, p),
        child: const Text('Archiver'),
      ),
    ];
  }
}
