import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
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
import 'project_actions.dart';
import 'project_calendar.dart';
import 'project_carousel.dart';
import 'project_media.dart';
import 'project_form.dart';
import 'project_view.dart';
import 'suspend_screen.dart';

/// What the project needs, and what can be done with it.
class ProjectDetails extends ConsumerWidget {
  const ProjectDetails(
    this.view, {
    required this.isAlone,
    required this.onCreate,
    this.onMakeMain,
    super.key,
  });

  final ProjectView view;

  /// Whether there is no other project.
  final bool isAlone;
  final VoidCallback onCreate;

  /// Null when it cannot become the main project.
  final VoidCallback? onMakeMain;

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
    final p = view.project;
    final repository = ref.read(repositoryProvider);
    final s = ref.read(snapshotProvider).value ?? BudgetSnapshot.empty;
    await archivePocket(
      context,
      ref,
      pocket: p.pocket,
      project: p,
      name: p.name,
      title: 'Archiver ${p.name} ?',
      consequence:
          "Tu pourras créer un autre projet. L'historique garde celui-ci.",
      warning: s.mediaOf(p.id).isEmpty ? null : mediaErasedText,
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
    final p = view.project;
    final today = ref.watch(todayProvider);
    final c = context.colors;
    final text = context.text;
    // It may no longer be the first one: the screen stays on it.
    void stay() => ref.read(selectedProjectProvider.notifier).choose(p.id);
    void save(Project changed) {
      stay();
      final repository = ref.read(repositoryProvider);
      trySaving(context, () => repository.saveProject(changed));
    }

    final isSuspended = p.isActive && p.isSuspendedOn(today);
    final suspension = p.isActive ? p.suspensionOn(today) : null;
    final main = FilledButton(
      style: _sideBySide,
      onPressed: !p.isActive
          ? () {
              stay();
              resumeProject(context, ref, p);
            }
          : isSuspended
          ? () => save(p.endSuspension(today))
          : () => openScreen(context, MoveMoneyScreen(to: p.pocket)),
      child: Text(
        !p.isActive
            ? 'Reprendre'
            : isSuspended
            ? 'Reprendre maintenant'
            : 'Cotiser',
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

    final margin = EdgeInsets.symmetric(horizontal: pageMargin(context));
    final top = Column(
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
        if (suspension != null && !isSuspended) ...[
          const SizedBox(height: 4),
          Text(
            'Suspendu à partir du '
            '${formatDate(suspension.start, today: today)}, reprise le '
            '${formatDate(suspension.until, today: today)}',
            style: text.bodyMedium,
          ),
        ],
        if (view.needed case final needed?) ...[
          const SizedBox(height: 4),
          Text(needed, style: text.bodyMedium),
        ],
        if (view.advisedMonthly case final monthly?)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => openScreen(
                context,
                ProjectForm(editing: p, monthly: monthly),
              ),
              child: const Text('Ajuster ma cotisation'),
            ),
          ),
        if (view.remaining > 0 && (p.daysLeftOn(today) ?? -1) < 0)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => openScreen(context, ProjectForm(editing: p)),
              icon: const Icon(MilegoIcons.calendar, size: 20),
              label: Text(
                p.deadline == null
                    ? 'Choisir une échéance'
                    : 'Choisir une nouvelle échéance',
              ),
            ),
          ),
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
        if (p.description.isNotEmpty) ...[
          const SectionTitle('Description'),
          Panel(child: Text(p.description, style: text.bodyLarge)),
        ],
        ProjectMediaSection(p),
        const SectionTitle('Calendrier'),
      ],
    );
    final bottom = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
            if (onMakeMain case final onMakeMain?)
              ListRow.action(
                icon: MilegoIcons.flag,
                label: 'En faire le projet principal',
                onTap: onMakeMain,
              ),
            ListRow.action(
              icon: MilegoIcons.plus,
              label: 'Nouveau projet',
              onTap: onCreate,
            ),
            ListRow.action(
              icon: MilegoIcons.arrowLeftRight,
              label: "Retirer de l'argent",
              onTap: view.card.saved > 0
                  ? () => openScreen(context, MoveMoneyScreen(from: p.pocket))
                  : null,
            ),
            if (p.isActive)
              ListRow.action(
                icon: MilegoIcons.calendar,
                label: suspension == null
                    ? 'Suspendre pour une période'
                    : 'Modifier la suspension',
                onTap: () {
                  stay();
                  openScreen(context, SuspendScreen(p));
                },
              ),
            if (suspension != null && !isSuspended)
              ListRow.action(
                icon: MilegoIcons.x,
                label: 'Annuler la suspension',
                onTap: () => save(p.endSuspension(today)),
              ),
            if (p.isActive)
              ListRow.action(
                icon: MilegoIcons.pause,
                // Below other projects, it says which one.
                label: isAlone
                    ? 'Mettre en pause'
                    : 'Mettre ${p.name} en pause',
                onTap: () => save(p.pause(today)),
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
              onTap: () => _archive(context, ref),
            ),
          ],
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(padding: margin, child: top),
        // Seven days need the whole width to be large enough to touch.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: ProjectCalendar(p),
        ),
        Padding(padding: margin, child: bottom),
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
