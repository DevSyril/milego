import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/dock.dart';
import '../../core/layout.dart';
import '../../core/masking.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../home/home_view.dart';
import '../reserves/reserve_section.dart';
import 'envelope_form.dart';
import 'envelope_screen.dart';
import 'pocket_row.dart';

class EnvelopesScreen extends ConsumerWidget {
  const EnvelopesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final lines = homeViewOf(s, ref.watch(todayProvider)).envelopes;
    final margin = pageMargin(context);
    return PlainBars(
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: ReorderableListView.builder(
            padding: EdgeInsets.fromLTRB(
              margin,
              12,
              margin,
              DockScope.clearanceOf(context),
            ),
            buildDefaultDragHandles: false,
            proxyDecorator: (child, _, animation) => ScaleTransition(
              scale: animation.drive(Tween(begin: 1, end: 1.02)),
              child: Material(type: MaterialType.transparency, child: child),
            ),
            header: const Padding(
              padding: EdgeInsets.only(bottom: 20),
              child: PageTitle('Enveloppes'),
            ),
            itemCount: lines.length,
            onReorderItem: (from, to) {
              final ids = [for (final l in lines) l.envelope.id];
              ids.insert(to, ids.removeAt(from));
              final repository = ref.read(repositoryProvider);
              trySaving(context, () => repository.reorderEnvelopes(ids));
            },
            itemBuilder: (context, i) => _EnvelopeRow(
              lines[i],
              key: ValueKey(lines[i].envelope.id),
              handle: ReorderableDragStartListener(
                index: i,
                child: SizedBox.square(
                  dimension: 48,
                  child: Icon(
                    MilegoIcons.gripVertical,
                    color: context.colors.softInk,
                    semanticLabel: "Changer l'ordre",
                  ),
                ),
              ),
            ),
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: () => openScreen(context, const EnvelopeForm()),
                  icon: const Icon(MilegoIcons.plus),
                  label: const Text('Nouvelle enveloppe'),
                ),
                const ReserveSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EnvelopeRow extends StatelessWidget {
  const _EnvelopeRow(this.line, {required this.handle, super.key});

  final EnvelopeLine line;
  final Widget handle;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final pace = line.pace ?? 0;
    return PocketRow(
      art: artOf(line.envelope.name),
      name: line.envelope.name,
      onTap: () => openScreen(context, EnvelopeScreen(line.envelope.id)),
      value: line.flag == EnvelopeFlag.overspent
          ? null
          : AmountText(
              pace > 0
                  ? '${formatFrancs(pace)}/jour'
                  : formatFrancs(line.available),
              style: text.titleMedium,
            ),
      below: switch (line.flag) {
        EnvelopeFlag.overspent => ErrorLine(
          style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
          child: Text('il manque ${formatFrancs(-line.available)}'),
        ),
        EnvelopeFlag.fast => Row(
          children: [
            Icon(
              MilegoIcons.trendingUp,
              size: 16,
              color: context.colors.softInk,
            ),
            const SizedBox(width: 4),
            Flexible(child: Text('part vite', style: text.bodySmall)),
          ],
        ),
        EnvelopeFlag.none => null,
      },
      trailing: handle,
    );
  }
}
