import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/masking.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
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
  Widget build(BuildContext context, WidgetRef ref) => Card.outlined(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AmountText(
            wishText(purchase),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => _drop(context, ref),
                child: const Text('Laisser tomber'),
              ),
              FilledButton.tonal(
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
