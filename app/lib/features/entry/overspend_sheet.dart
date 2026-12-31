import 'package:budget_engine/budget_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/pocket_icon.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../project/project_view.dart';
import 'overspend.dart';

/// Lets the user choose where the missing money comes from. Returns the
/// operations recorded, so that they can be undone with what caused them.
Future<List<String>> showOverspendSheet(
  BuildContext context,
  Envelope envelope,
) async {
  final covers = <String>[];
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    sheetAnimationStyle: Motion.isReduced(context)
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: Motion.medium,
            reverseDuration: Motion.lower,
            curve: Motion.arrive,
            reverseCurve: Motion.leave,
          ),
    builder: (_) => _OverspendSheet(envelope.id, covers),
  );
  return covers;
}

class _OverspendSheet extends ConsumerStatefulWidget {
  const _OverspendSheet(this.envelopeId, this.covers);

  final String envelopeId;
  final List<String> covers;

  @override
  ConsumerState<_OverspendSheet> createState() => _OverspendSheetState();
}

class _OverspendSheetState extends ConsumerState<_OverspendSheet> {
  bool _saving = false;

  Future<void> _cover(Envelope envelope, CoverSource source) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final repository = ref.read(repositoryProvider);
      final messenger = ScaffoldMessenger.of(context);
      final movements = move(
        from: source.pocket,
        to: envelope.pocket,
        amount: source.amount,
        journal: (await repository.load()).journal,
        on: ref.read(todayProvider),
        newId: ref.read(newIdProvider),
      );
      final saved = await trySavingWith(
        messenger,
        () => repository.record(movements),
      );
      if (!saved) {
        // The message is behind the sheet.
        if (mounted) Navigator.pop(context);
        return;
      }
      Touch.saved();
      widget.covers.add(movements.first.operationId);
      // An older undo would ignore this transfer.
      messenger.removeCurrentSnackBar();
      final after = await repository.load();
      if (!mounted) return;
      if (missingIn(after, envelope, ref.read(todayProvider)) == 0) {
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value;
    final today = ref.watch(todayProvider);
    final envelope = s?.envelopes
        .where((e) => e.id == widget.envelopeId)
        .firstOrNull;
    if (s == null || envelope == null) return const SizedBox.shrink();
    final missing = missingIn(s, envelope, today);
    if (missing == 0) return const SizedBox(height: 120);
    final sources = coverSources(s, envelope, today);
    final c = context.colors;
    final text = context.text;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Icon(MilegoIcons.circleAlert, size: 26, color: c.error),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LimitedTextScale(
                  child: Text(
                    'Il manque ${formatFrancs(missing)} dans ${envelope.name}',
                    style: text.headlineSmall,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            sources.isEmpty
                ? "Aucune autre poche n'a d'argent pour l'instant."
                : "D'où vient cet argent ?",
            style: text.bodyLarge,
          ),
          if (sources.isNotEmpty) ...[
            const SizedBox(height: 16),
            Panel(
              color: c.ground,
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final source in sources)
                    ListRow(
                      leading: PocketIcon(source.pocket, name: source.name),
                      title: Text(source.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Prendre ${formatFrancs(source.amount)}'),
                          if (source.pocket.kind == PocketKind.project)
                            Text(
                              projectDelayText(
                                source.projectDelayDays,
                                name: projectNameIn(s, source.pocket, today),
                              ),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: c.ink,
                              ),
                            ),
                          if (reducesLaterWeeks(s, source.pocket, today))
                            const Text(laterWeeksText),
                        ],
                      ),
                      trailing: const RowArrow(),
                      isDisabled: _saving,
                      onTap: _saving ? null : () => _cover(envelope, source),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Plus tard'),
          ),
        ],
      ),
    );
  }
}
