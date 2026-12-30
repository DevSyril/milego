import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import 'project_details.dart';
import 'project_tile.dart';
import 'project_view.dart';

/// One of the projects that are not on the tab.
class ProjectPage extends ConsumerWidget {
  const ProjectPage(this.id, {super.key});

  final String id;

  Future<void> _makeMain(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(repositoryProvider);
    final saved = await trySaving(context, () => repository.setMainProject(id));
    // The tab now shows it.
    if (saved && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final p = s.projects.where((p) => p.id == id).firstOrNull;
    final view = p == null ? null : projectViewOf(s, today, p);
    return MilegoPage(
      title: 'Projet',
      children: [
        if (view != null) ...[
          Panel(
            color: MilegoColors.palm,
            radius: Radii.panel,
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: ProjectStanding(view.card, today, isLarge: true),
          ),
          const SizedBox(height: 24),
          ProjectDetails(
            view,
            onMakeMain: view.project.isActive && s.mainProject?.id != id
                ? () => _makeMain(context, ref)
                : null,
            onClosed: () => Navigator.pop(context),
          ),
        ],
      ],
    );
  }
}
