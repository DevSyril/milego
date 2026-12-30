import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/progress_line.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import 'stats_view.dart';

const _shownWeeks = 8;

/// What a tester can send without revealing anything about their money.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final stats = statsOf(s, ref.watch(todayProvider));
    final weeks = stats.entriesPerWeek;
    final first = weeks.length > _shownWeeks ? weeks.length - _shownWeeks : 0;
    final shown = weeks.skip(first);
    final most = shown.fold(1, (int max, w) => w > max ? w : max);
    final text = context.text;
    return MilegoPage(
      title: 'Mes statistiques',
      children: [
        Text(
          "Ces chiffres restent sur ton téléphone, et aucun montant n'y "
          'figure.',
          style: text.bodyLarge!.copyWith(color: context.colors.softInk),
        ),
        const SizedBox(height: 20),
        ListCard(
          children: [
            _Line(
              'Noter une dépense, le plus souvent',
              switch (stats.medianEntryMillis) {
                null => 'Pas encore',
                final millis => formatSeconds(millis),
              },
            ),
            _Line("« Je peux me l'offrir ? »", '${stats.affordCount} fois'),
            _Line('Cotisations au projet', '${stats.contributionCount} fois'),
          ],
        ),
        const SectionTitle('Dépenses notées'),
        ListCard(
          children: [
            for (var i = first; i < weeks.length; i++)
              _Line('Semaine ${i + 1}', '${weeks[i]}', share: weeks[i] / most),
          ],
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.share});

  final String label;
  final String value;

  /// Compared with the best week.
  final double? share;

  @override
  Widget build(BuildContext context) => ListRow(
    title: Text(label),
    value: Text(value),
    subtitle: switch (share) {
      null => null,
      final share => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: ProgressLine(share),
      ),
    },
  );
}
