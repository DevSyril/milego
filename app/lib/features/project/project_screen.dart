import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/dock.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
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
    final margin = pageMargin(context);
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
                      child: view == null
                          ? NoProject(
                              text:
                                  'Une moto, un terrain, des études : dis ce '
                                  'que tu veux réunir, et vois la date se '
                                  'rapprocher.',
                              onCreate: () =>
                                  openScreen(context, const ProjectForm()),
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
                          : _Project(
                              view,
                              today,
                              onArchive: () =>
                                  _archive(context, ref, view.project),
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
  const _Flood({required this.child});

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
                'Projet',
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

class _Project extends ConsumerWidget {
  const _Project(this.view, this.today, {required this.onArchive});

  final ProjectView view;
  final Day today;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = view.project;
    final c = context.colors;
    final text = context.text;
    void save(Project changed) {
      final repository = ref.read(repositoryProvider);
      trySaving(context, () => repository.saveProject(changed));
    }

    final main = FilledButton(
      style: _sideBySide,
      onPressed: p.isActive
          ? () => openScreen(context, MoveMoneyScreen(to: p.pocket))
          : () => save(
              p.copyWith(status: ProjectStatus.active, resumedOn: today),
            ),
      child: Text(
        p.isActive ? 'Cotiser' : 'Reprendre',
        textAlign: TextAlign.center,
      ),
    );
    final adjust = OutlinedButton(
      style: _sideBySide,
      onPressed: () => openScreen(context, ProjectForm(editing: p)),
      child: const Text('Ajuster le projet', textAlign: TextAlign.center),
    );
    final isNarrow =
        isLargeText(context) || MediaQuery.sizeOf(context).width < 340;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (view.card.saved < 0)
          ErrorLine(
            style: text.titleLarge,
            child: Text(
              'Il manque ${formatFrancs(-view.card.saved)} dans ce projet',
            ),
          )
        else if (view.remaining > 0)
          Text(
            'Encore ${formatFrancs(view.remaining)} à réunir',
            style: text.titleLarge,
          ),
        if (view.rateText case final rate?) ...[
          const SizedBox(height: 4),
          Text(rate, style: text.bodyMedium),
        ],
        const SizedBox(height: 18),
        if (isNarrow) ...[
          main,
          const SizedBox(height: 10),
          adjust,
        ] else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 9, child: main),
                const SizedBox(width: 10),
                Expanded(flex: 10, child: adjust),
              ],
            ),
          ),
        if (view.milestones.isNotEmpty) ...[
          const SectionTitle('Paliers'),
          ListCard(
            children: [
              for (final m in view.milestones)
                ListRow(
                  leading: _MilestoneDisc(isReached: m.isReached),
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
          ),
        ],
        if (view.recent.isNotEmpty) ...[
          const SectionTitle('Derniers mouvements'),
          ListCard(
            children: [
              for (final m in view.recent)
                ListRow(
                  title: Text(formatDay(m.date, today: today)),
                  value: Text(
                    '${m.amount > 0 ? '+' : ''}${formatFrancs(m.amount)}',
                    style: m.amount > 0 ? TextStyle(color: c.action) : null,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 28),
        ListCard(
          children: [
            ListRow.action(
              icon: MilegoIcons.arrowLeftRight,
              label: "Retirer de l'argent",
              onTap: view.card.saved > 0
                  ? () => openScreen(context, MoveMoneyScreen(from: p.pocket))
                  : null,
            ),
            if (p.isActive)
              ListRow.action(
                icon: MilegoIcons.pause,
                label: 'Mettre en pause',
                onTap: () => save(p.copyWith(status: ProjectStatus.paused)),
              ),
            ListRow.action(
              icon: MilegoIcons.circleCheck,
              label: 'Terminer le projet',
              onTap: view.card.saved >= 0
                  ? () => openScreen(context, FinishProjectScreen(p))
                  : null,
            ),
            ListRow.action(
              icon: MilegoIcons.archive,
              label: 'Archiver',
              onTap: onArchive,
            ),
          ],
        ),
      ],
    );
  }

  static const _sideBySide = ButtonStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    minimumSize: WidgetStatePropertyAll(Size(64, 56)),
  );
}

/// Fills up when the milestone is reached.
class _MilestoneDisc extends StatelessWidget {
  const _MilestoneDisc({required this.isReached});

  final bool isReached;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: isReached ? 'Atteint' : 'À venir',
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.short),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isReached ? c.action : c.action.withValues(alpha: 0),
          border: isReached ? null : Border.all(color: c.control, width: 2),
        ),
        child: isReached
            ? Icon(MilegoIcons.check, size: 16, color: c.onAction)
            : null,
      ),
    );
  }
}
