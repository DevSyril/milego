import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../home/home_screen.dart';
import '../home/home_view.dart';
import '../reserves/reserve_section.dart';
import 'envelope_form.dart';
import 'envelope_screen.dart';

class EnvelopesScreen extends ConsumerWidget {
  const EnvelopesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final lines = homeViewOf(s, ref.watch(todayProvider)).envelopes;
    return Scaffold(
      appBar: AppBar(title: const Text('Enveloppes')),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 96),
        buildDefaultDragHandles: false,
        itemCount: lines.length,
        onReorderItem: (from, to) {
          final ids = [for (final l in lines) l.envelope.id];
          ids.insert(to, ids.removeAt(from));
          final repository = ref.read(repositoryProvider);
          trySaving(context, () => repository.reorderEnvelopes(ids));
        },
        itemBuilder: (context, i) => Row(
          key: ValueKey(lines[i].envelope.id),
          children: [
            Expanded(
              child: EnvelopeTile(
                lines[i],
                onTap: () =>
                    openScreen(context, EnvelopeScreen(lines[i].envelope.id)),
              ),
            ),
            ReorderableDragStartListener(
              index: i,
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.drag_handle,
                  semanticLabel: "Changer l'ordre",
                ),
              ),
            ),
          ],
        ),
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () => openScreen(context, const EnvelopeForm()),
              icon: const Icon(Icons.add),
              label: const Text('Nouvelle enveloppe'),
            ),
            const SizedBox(height: 16),
            const ReserveSection(),
          ],
        ),
      ),
    );
  }
}
