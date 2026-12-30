import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    return Scaffold(
      appBar: AppBar(title: const Text('Mes statistiques')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Ces chiffres restent sur ton téléphone, et aucun montant n'y "
              'figure.',
            ),
            const SizedBox(height: 16),
            _Line(
              'Noter une dépense, le plus souvent',
              switch (stats.medianEntryMillis) {
                null => 'Pas encore',
                final millis => formatSeconds(millis),
              },
            ),
            _Line("« Je peux me l'offrir ? »", '${stats.affordCount} fois'),
            _Line('Cotisations au projet', '${stats.contributionCount} fois'),
            const SizedBox(height: 16),
            Text(
              'Dépenses notées',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (var i = first; i < weeks.length; i++)
              _Line('Semaine ${i + 1}', '${weeks[i]}'),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 16,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    ),
  );
}
