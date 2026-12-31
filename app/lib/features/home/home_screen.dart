import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/counted_amount.dart';
import '../../core/dock.dart';
import '../../core/layout.dart';
import '../../core/mark.dart';
import '../../core/masking.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/navigation.dart';
import '../../core/pressable.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../afford/afford_view.dart';
import '../afford/postponed_card.dart';
import '../backup/backup_card.dart';
import '../checkup/checkup_card.dart';
import '../coach/challenge_card.dart';
import '../coach/coach_card.dart';
import '../entry/overspend_sheet.dart';
import '../envelopes/envelope_screen.dart';
import '../envelopes/move_money_screen.dart';
import '../income/income_screen.dart';
import '../opening/curtain.dart';
import '../project/project_carousel.dart';
import '../project/project_form.dart';
import '../project/project_tile.dart';
import '../settings/settings_screen.dart';
import 'envelope_tile.dart';
import 'home_view.dart';

/// Project first, then the money without a use, then each envelope.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({required this.onProject, super.key});

  /// Shows the project tab.
  final VoidCallback onProject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final view = homeViewOf(s, today);
    final project = view.project;
    final isMasked = s.settings.hidesAmounts;
    final margin = pageMargin(context);

    return PlainBars(
      child: Scaffold(
        body: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: AmountMask(
                isOn: isMasked,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    margin,
                    4,
                    margin,
                    DockScope.clearanceOf(context),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(isMasked: isMasked),
                      const SizedBox(height: 12),
                      for (final p in duePurchases(s, today)) PostponedCard(p),
                      CurtainTarget(
                        child: project != null
                            ? ProjectTile(
                                project,
                                today,
                                onTap: () {
                                  // The first card is this project.
                                  ref
                                      .read(selectedProjectProvider.notifier)
                                      .choose(null);
                                  onProject();
                                },
                              )
                            : NoProjectTile(
                                onCreate: () =>
                                    openScreen(context, const ProjectForm()),
                              ),
                      ),
                      const SizedBox(height: 12),
                      _UnallocatedTile(view.unallocated),
                      if (view.envelopes.isNotEmpty) ...[
                        const SectionTitle('Enveloppes'),
                        EnvelopeGrid(
                          view.envelopes,
                          onTap: (line) => line.flag == EnvelopeFlag.overspent
                              ? showOverspendSheet(context, line.envelope)
                              : openScreen(
                                  context,
                                  EnvelopeScreen(line.envelope.id),
                                ),
                        ),
                      ],
                      const ChallengeCard(),
                      const CoachCard(),
                      const CheckupCard(),
                      const BackupCard(),
                    ],
                  ),
                ),
              ),
            ),
            const _BottomFade(),
          ],
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.isMasked});

  final bool isMasked;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    children: [
      const Expanded(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Logotype(),
        ),
      ),
      RoundIconButton(
        tooltip: isMasked ? 'Afficher les montants' : 'Masquer les montants',
        onPressed: () {
          final repository = ref.read(repositoryProvider);
          trySaving(context, () => repository.setHidesAmounts(!isMasked));
        },
        icon: isMasked ? MilegoIcons.eyeOff : MilegoIcons.eye,
      ),
      const SizedBox(width: 8),
      RoundIconButton(
        tooltip: 'Réglages',
        onPressed: () => openScreen(context, const SettingsScreen()),
        icon: MilegoIcons.settings,
      ),
    ],
  );
}

/// What scrolls behind the floating buttons goes away softly.
class _BottomFade extends StatelessWidget {
  const _BottomFade();

  @override
  Widget build(BuildContext context) {
    final ground = context.colors.ground;
    // Nothing shows between the buttons and the bar.
    final solid = MediaQuery.paddingOf(context).bottom + dockGap + 12;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: solid + 64,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [ground.withValues(alpha: 0), ground, ground],
              stops: [0, 64 / (solid + 64), 1],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnallocatedTile extends StatelessWidget {
  const _UnallocatedTile(this.amount);

  final int amount;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final isShort = amount < 0;
    final value = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('À répartir', style: text.bodyMedium),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isShort) ...[
                Icon(MilegoIcons.circleAlert, size: 22, color: c.error),
                const SizedBox(width: 6),
              ],
              CountedAmount(
                amount,
                style: context.moreText.amountM.copyWith(
                  color: isShort ? c.error : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final income = OutlinedButton.icon(
      onPressed: () => openScreen(context, const IncomeScreen()),
      icon: const Icon(MilegoIcons.arrowDownLeft),
      label: const Text('Argent reçu'),
    );

    return Pressable(
      onTap: () => openScreen(
        context,
        amount > 0
            ? const MoveMoneyScreen(from: Pocket.unallocated)
            : const IncomeScreen(),
      ),
      radius: Radii.card,
      holdsButtons: true,
      child: Panel(
        padding: const EdgeInsets.fromLTRB(20, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isLargeText(context)) ...[
              value,
              const SizedBox(height: 8),
              income,
            ] else
              Row(
                children: [
                  Expanded(child: value),
                  const SizedBox(width: 12),
                  income,
                ],
              ),
            if (isShort) ...[
              const SizedBox(height: 6),
              Text(
                'Ton prochain revenu comblera ce manque.',
                style: text.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
