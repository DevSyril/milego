import 'package:budget_engine/budget_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import 'overspend.dart';

/// Lets the user choose where the missing money comes from.
Future<void> showOverspendSheet(BuildContext context, Envelope envelope) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _OverspendSheet(envelope.id),
    );

class _OverspendSheet extends ConsumerStatefulWidget {
  const _OverspendSheet(this.envelopeId);

  final String envelopeId;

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
      await repository.record(
        move(
          from: source.pocket,
          to: envelope.pocket,
          amount: source.amount,
          journal: (await repository.load()).journal,
          on: ref.read(todayProvider),
          newId: ref.read(newIdProvider),
        ),
      );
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
    final text = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Il manque ${formatFrancs(missing)} dans ${envelope.name}',
            style: text.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            sources.isEmpty
                ? "Aucune autre poche n'a d'argent pour l'instant."
                : "D'où vient cet argent ?",
            style: text.bodyLarge,
          ),
          const SizedBox(height: 12),
          for (final c in sources)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              enabled: !_saving,
              title: Text(c.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Prendre ${formatFrancs(c.amount)}'),
                  if (c.pocket.kind == PocketKind.project)
                    Text(projectDelayText(c.projectDelayDays)),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _cover(envelope, c),
            ),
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
