import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/art.dart';
import '../../core/layout.dart';
import '../../core/milego_icons.dart';
import '../../core/navigation.dart';
import '../../core/progress_line.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../envelopes/pocket_row.dart';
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
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Réserves', top: 24),
        if (s.reserves.isEmpty)
          Panel(
            child: Row(
              children: [
                const ArtImage(Art.reserve, size: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Pour une dépense dont tu connais la date : rentrée, '
                    'fête, assurance.',
                    style: text.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
        for (final r in s.reserves)
          if (reserveLineOf(s, r, today) case final line)
            PocketRow(
              art: Art.reserve,
              name: r.name,
              onTap: () => openScreen(context, ReserveScreen(r.id)),
              below: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${line.summary}\n${formatDate(r.due, today: today)}',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  ProgressLine(line.saved / r.target, height: 6),
                ],
              ),
              trailing: const Padding(
                padding: EdgeInsetsDirectional.only(start: 8, end: 14),
                child: RowArrow(),
              ),
            ),
        TextButton.icon(
          onPressed: () => openScreen(context, const ReserveForm()),
          icon: const Icon(MilegoIcons.plus),
          label: const Text('Nouvelle réserve'),
        ),
      ],
    );
  }
}
