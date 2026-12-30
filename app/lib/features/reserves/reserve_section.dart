import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/navigation.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import 'reserve_form.dart';
import 'reserve_screen.dart';
import 'reserve_view.dart';

/// The dated expenses, below the envelopes.
class ReserveSection extends ConsumerWidget {
  const ReserveSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Réserves', style: text.titleMedium),
        if (s.reserves.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 4, right: 8),
            child: Text(
              'Pour une dépense dont tu connais la date : rentrée, fête, '
              'assurance.',
            ),
          ),
        for (final r in s.reserves)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(r.name),
            subtitle: Text(
              '${reserveLineOf(s, r, today).summary}\n'
              '${formatDate(r.due, today: today)}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openScreen(context, ReserveScreen(r.id)),
          ),
        TextButton.icon(
          onPressed: () => openScreen(context, const ReserveForm()),
          icon: const Icon(Icons.add),
          label: const Text('Nouvelle réserve'),
        ),
      ],
    );
  }
}
