import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/masking.dart';
import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../envelopes/envelope_screen.dart';
import '../envelopes/move_money_screen.dart';
import '../project/project_form.dart';
import 'advice_view.dart';

/// The advice of the day, or nothing.
class CoachCard extends ConsumerStatefulWidget {
  const CoachCard({super.key});

  @override
  ConsumerState<CoachCard> createState() => _CoachCardState();
}

class _CoachCardState extends ConsumerState<CoachCard> {
  Day? _markedOn;

  /// Remembers what is on screen, so that nothing replaces it today.
  void _mark(BudgetSnapshot s, Advice advice, Day today) {
    if (_markedOn == today || s.settings.shownOn == today) return;
    _markedOn = today;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        await ref.read(repositoryProvider).markAdviceShown(advice, today);
      } on StorageException {
        // At worst another advice shows up today.
      }
    });
  }

  void _act(BudgetSnapshot s, Advice a, Day today) {
    switch (a.rule) {
      case AdviceRule.lateReserve:
        final free = max(0, s.journal.balance(Pocket.unallocated));
        openScreen(
          context,
          MoveMoneyScreen(
            from: free > 0 ? Pocket.unallocated : null,
            to: Pocket.reserve(a.targetId),
            amount: min(free, a.amount),
          ),
        );
      case AdviceRule.fastEnvelope:
        openScreen(context, EnvelopeScreen(a.targetId));
      case AdviceRule.stalledProject:
        openScreen(context, MoveMoneyScreen(to: Pocket.project(a.targetId)));
      case AdviceRule.unusualRise || AdviceRule.smallExpenses:
        _proposeChallenge(s, a.targetId, today);
      case AdviceRule.likelyLeftover:
        openScreen(
          context,
          MoveMoneyScreen(
            from: Pocket.envelope(a.targetId),
            to: s.activeProject!.pocket,
            amount: a.amount,
          ),
        );
    }
  }

  Future<void> _proposeChallenge(
    BudgetSnapshot s,
    String envelopeId,
    Day today,
  ) async {
    final envelope = s.envelopes.firstWhere((e) => e.id == envelopeId);
    final c = proposeChallenge(envelope, s.journal, today);
    if (c == null) return;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text('Un défi en ${envelope.name}'),
        content: Text(
          'Du ${formatDate(c.week.start, today: today)} au '
          '${formatDate(c.week.end, today: today)}, dépenser '
          '${formatFrancs(c.target)} au plus.\n\n'
          "D'habitude, c'est ${formatFrancs(c.reference)} par semaine.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("J'accepte"),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    final repository = ref.read(repositoryProvider);
    await trySaving(
      context,
      () => repository.saveChallenge(c, ChallengeState.active),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value;
    final today = ref.watch(todayProvider);
    final advice = s == null ? null : todaysAdvice(s, today);
    if (s == null || advice == null) return const SizedBox.shrink();
    _mark(s, advice, today);
    final view = adviceViewOf(s, advice, today);

    return CoachPanel(
      title: 'Conseil du jour',
      text: view.text,
      actions: [
        TextButton(
          onPressed: () {
            final repository = ref.read(repositoryProvider);
            trySaving(
              context,
              () => repository.refuseAdvice(advice.key, today),
            );
          },
          child: const Text('Pas maintenant'),
        ),
        if (advice.rule == AdviceRule.stalledProject)
          TextButton(
            onPressed: () =>
                openScreen(context, ProjectForm(editing: s.activeProject)),
            child: const Text('Ajuster'),
          ),
        FilledButton.tonal(
          onPressed: () => _act(s, advice, today),
          child: AmountText(view.actionLabel),
        ),
      ],
    );
  }
}

/// Where the coach speaks: advice and challenges look alike.
class CoachPanel extends StatelessWidget {
  const CoachPanel({
    required this.title,
    required this.text,
    this.note,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String text;
  final String? note;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return Card.outlined(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AmountText(title, style: styles.titleMedium),
            const SizedBox(height: 4),
            AmountText(text, style: styles.bodyLarge),
            if (note case final note?)
              AmountText(note, style: styles.bodyLarge),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(alignment: WrapAlignment.end, spacing: 8, children: actions),
            ],
          ],
        ),
      ),
    );
  }
}
