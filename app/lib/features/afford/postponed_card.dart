import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/layout.dart';
import '../../core/masking.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/undo.dart';
import '../../data/providers.dart';
import 'afford_screen.dart';
import 'afford_view.dart';

/// A purchase the user wanted to think about.
class PostponedCard extends ConsumerWidget {
  const PostponedCard(this.purchase, {super.key});

  final PostponedPurchase purchase;

  Future<void> _drop(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(repositoryProvider);
    final saved = await trySaving(
      context,
      () => repository.dropPostponed(purchase.id),
    );
    if (!saved || !context.mounted) return;
    showUndo(
      context,
      "C'est oublié. Ton argent reste où il est.",
      () => repository.postpone(purchase),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final envelope = ref
        .watch(snapshotProvider)
        .value
        ?.envelopes
        .where((e) => e.id == purchase.envelopeId)
        .firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ArtImage(artOf(envelope?.name ?? ''), size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: AmountText(
                    wishText(purchase),
                    style: context.text.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => _drop(context, ref),
                  child: const Text('Laisser tomber'),
                ),
                OutlinedButton(
                  onPressed: () =>
                      openScreen(context, AffordScreen(postponed: purchase)),
                  child: const Text('Voir'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
