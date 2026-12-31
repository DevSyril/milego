import 'package:budget_engine/budget_engine.dart' hide settleChallenge;
import 'package:budget_engine/budget_engine.dart'
    as engine
    show settleChallenge;
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/masking.dart';
import '../../core/money.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/providers.dart';
import '../project/project_view.dart';
import 'coach_card.dart';

/// The challenge under way, then its result until the user closes it.
class ChallengeCard extends ConsumerStatefulWidget {
  const ChallengeCard({super.key});

  @override
  ConsumerState<ChallengeCard> createState() => _ChallengeCardState();
}

class _ChallengeCardState extends ConsumerState<ChallengeCard> {
  bool _saving = false;

  Future<void> _settle(
    Challenge c,
    Envelope e, {
    required bool transfer,
  }) async {
    if (_saving) return;
    setState(() => _saving = true);
    final repository = ref.read(repositoryProvider);
    try {
      final s = await repository.load();
      final today = ref.read(todayProvider);
      final project = _receiver(s, today);
      final movements = !transfer || project == null
          ? const <Movement>[]
          : engine.settleChallenge(
              challenge: c,
              envelope: e,
              project: project,
              journal: s.journal,
              today: today,
              startDay: s.settings.startDay,
              newId: ref.read(newIdProvider),
            );
      if (!mounted) return;
      final saved = await trySaving(
        context,
        () => repository.settleChallenge(c, movements),
      );
      if (!saved || movements.isEmpty || !mounted) return;
      showUndo(
        context,
        '${formatFrancs(movements.single.amount)} versés à '
        '${projectNameIn(s, project!.pocket, today) ?? 'ton projet'}.',
        () => repository.revert(
          undo: [movements.single.operationId],
          challenge: c,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// The project the savings can go to: a suspended one receives nothing.
  Project? _receiver(BudgetSnapshot s, Day today) {
    final main = s.mainProjectOn(today);
    return main != null && main.isRunningOn(today) ? main : null;
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value;
    final today = ref.watch(todayProvider);
    final c = s?.activeChallenge;
    final e = s?.envelopes.where((e) => e.id == c?.envelopeId).firstOrNull;
    if (s == null || c == null || e == null) return const SizedBox.shrink();
    if (today > c.week.end) return _result(s, c, e, today);

    final title = 'Défi en ${e.name}';
    if (today < c.week.start) {
      return CoachPanel(
        title: title,
        text:
            'Il commence le ${formatDate(c.week.start, today: today)}. '
            'Objectif : ${formatFrancs(c.target)} au plus.',
      );
    }
    final spent = s.journal.spent(e.pocket, c.week);
    return CoachPanel(
      title: title,
      text:
          "${formatFrancs(spent)} sur ${formatFrancs(c.target)}, jusqu'à "
          'dimanche.',
      progress: c.target == 0 ? 1 : (spent / c.target).clamp(0, 1),
      note: spent <= c.target
          ? 'Encore ${formatFrancs(c.target - spent)} possibles.'
          : spent < c.reference
          ? "Objectif dépassé, l'économie peut encore compter."
          : 'Cette semaine ressemble aux autres. Tu pourras réessayer.',
    );
  }

  Widget _result(BudgetSnapshot s, Challenge c, Envelope e, Day today) {
    final savings = challengeSavings(c, s.journal);
    final share = challengeTransferable(
      c,
      e,
      s.journal,
      today,
      s.settings.startDay,
    );
    final swept = s.journal.movements
        .where(
          (m) =>
              m.kind == MovementKind.closing &&
              m.from == e.pocket &&
              m.date >= c.week.start,
        )
        .firstOrNull
        ?.to;
    final sweptTo = switch (swept?.kind) {
      null => null,
      PocketKind.project => projectNameIn(s, swept, today) ?? 'ton projet',
      _ => 'À répartir',
    };
    final project = _receiver(s, today);
    final canTransfer = project != null && share > 0;
    final name = projectNameIn(s, project?.pocket, today);
    final toProject = name == null ? 'au projet' : 'à $name';
    final gain = canTransfer
        ? projectGain(s, project, share, today, from: e.pocket)
        : null;
    VoidCallback? settle({required bool transfer}) =>
        _saving ? null : () => _settle(c, e, transfer: transfer);

    return CoachPanel(
      title: savings > 0
          ? '${formatFrancs(savings)} économisés'
          : "Pas d'économie cette fois",
      text: savings == 0
          ? 'Ton défi en ${e.name} est fini. Tu pourras réessayer.'
          : canTransfer
          ? 'Ton défi en ${e.name} est fini. Verser cet argent '
                '$toProject ?'
          : share > 0
          ? 'Ton défi en ${e.name} est fini. Cet argent reste dans '
                "l'enveloppe."
          : sweptTo != null
          ? 'Ton défi en ${e.name} est fini. Cet argent est déjà passé dans '
                '$sweptTo à la fin de la période.'
          : "Ton défi en ${e.name} est fini, et l'enveloppe est vide.",
      note: gain == null ? null : projectGainText(gain, name: name),
      actions: canTransfer
          ? [
              TextButton(
                onPressed: settle(transfer: false),
                child: const Text('Garder'),
              ),
              OutlinedButton(
                onPressed: settle(transfer: true),
                child: AmountText('Verser ${formatFrancs(share)} $toProject'),
              ),
            ]
          : [
              TextButton(
                onPressed: settle(transfer: false),
                child: const Text('Fermer'),
              ),
            ],
    );
  }
}
