import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dock.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/navigation.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import 'project_actions.dart';
import 'project_details.dart';
import 'project_page.dart';
import 'project_tile.dart';
import 'project_view.dart';

class ProjectScreen extends ConsumerWidget {
  const ProjectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final view = projectViewOf(s, today);
    final others = openProjects(s, today).skip(1).toList();
    final margin = pageMargin(context);
    void create() => startProject(context, ref, s);
    return PlainBars(
      isTopDark: true,
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Stays behind the clock when the rest scrolls.
            ColoredBox(
              color: MilegoColors.palm,
              child: SizedBox(height: MediaQuery.paddingOf(context).top),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Flood(
                      title: others.isEmpty ? 'Projet' : 'Projet principal',
                      child: view == null
                          ? NoProject(
                              text:
                                  'Une moto, un terrain, des études : dis ce '
                                  'que tu veux réunir, et vois la date se '
                                  'rapprocher.',
                              onCreate: create,
                            )
                          : ProjectStanding(view.card, today, isLarge: true),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        margin,
                        24,
                        margin,
                        DockScope.clearanceOf(context),
                      ),
                      child: view == null
                          ? null
                          : ProjectDetails(
                              view,
                              others: others.isEmpty
                                  ? null
                                  : _Others(others, onCreate: create),
                              onCreate: others.isEmpty ? create : null,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The projects that are not the main one.
class _Others extends ConsumerWidget {
  const _Others(this.projects, {required this.onCreate});

  final List<Project> projects;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Autres projets'),
        ListCard(
          children: [
            for (final p in projects)
              if (projectViewOf(s, today, p)?.card case final card?)
                ListRow(
                  title: Text(card.name),
                  value: Text('${card.percent} %'),
                  subtitle: Text(projectStateText(card, today)),
                  trailing: const RowArrow(),
                  onTap: () => openScreen(context, ProjectPage(p.id)),
                ),
            ListRow.action(
              icon: MilegoIcons.plus,
              label: 'Nouveau projet',
              onTap: onCreate,
            ),
          ],
        ),
      ],
    );
  }
}

class _Flood extends StatelessWidget {
  const _Flood({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final margin = pageMargin(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: MilegoColors.palm,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(Radii.flood),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(margin, 16, margin, 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: context.text.titleSmall!.copyWith(
                  color: MilegoColors.onPalm,
                ),
              ),
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}
