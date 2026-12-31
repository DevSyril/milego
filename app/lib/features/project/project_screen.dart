import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dock.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import 'project_actions.dart';
import 'project_card_face.dart';
import 'project_carousel.dart';
import 'project_details.dart';
import 'project_tile.dart';
import 'project_view.dart';

/// Every project under way: swiping the cards changes all that is below.
class ProjectScreen extends ConsumerWidget {
  const ProjectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final projects = openProjects(s, today);
    final chosen = ref.watch(selectedProjectProvider);
    // The first one, when the chosen one is no longer there.
    final at = projects.indexWhere((p) => p.id == chosen);
    final selected = at < 0 ? 0 : at;
    final project = projects.isEmpty ? null : projects[selected];
    final mainId = s.mainProject?.id;
    final isAlone = projects.length < 2;
    final choice = ref.read(selectedProjectProvider.notifier);
    void create() => startProject(context, ref, s);

    Widget face(int i) => ProjectCardFace(
      projectViewOf(s, today, projects[i])!.card,
      media: s.mediaOf(projects[i].id),
      isAlone: isAlone,
      isMain: !isAlone && projects[i].id == mainId,
    );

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
                      title: isAlone ? 'Projet' : 'Projets',
                      isWide: !isAlone,
                      child: project == null
                          ? NoProject(
                              text:
                                  'Une moto, un terrain, des études : dis ce '
                                  'que tu veux réunir, et vois la date se '
                                  'rapprocher.',
                              onCreate: create,
                            )
                          : isAlone
                          ? face(0)
                          : ProjectCarousel(
                              cards: [
                                for (var i = 0; i < projects.length; i++)
                                  face(i),
                              ],
                              selected: selected,
                              onSelected: (i) => choice.choose(projects[i].id),
                            ),
                    ),
                    if (project != null)
                      Padding(
                        padding: EdgeInsets.only(
                          top: 24,
                          bottom: DockScope.clearanceOf(context),
                        ),
                        child: ProjectDetails(
                          projectViewOf(s, today, project)!,
                          key: ValueKey(project.id),
                          isAlone: isAlone,
                          onCreate: create,
                          onMakeMain: project.isActive && project.id != mainId
                              ? () {
                                  // It becomes the first card, still chosen.
                                  choice.choose(project.id);
                                  final repository = ref.read(
                                    repositoryProvider,
                                  );
                                  trySaving(
                                    context,
                                    () => repository.setMainProject(project.id),
                                  );
                                }
                              : null,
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

class _Flood extends StatelessWidget {
  const _Flood({required this.title, required this.child, this.isWide = false});

  final String title;
  final Widget child;

  /// Whether [child] goes from one side of the screen to the other.
  final bool isWide;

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
        padding: const EdgeInsets.only(top: 16, bottom: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: margin),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.text.titleSmall!.copyWith(
                    color: MilegoColors.onPalm,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isWide ? 0 : margin),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
