import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../entry/overspend_sheet.dart';
import '../envelopes/envelope_screen.dart';
import '../envelopes/move_money_screen.dart';
import '../income/income_screen.dart';
import '../settings/settings_screen.dart';
import 'create_project_screen.dart';
import 'home_view.dart';

/// Project first, then the money without a use, then each envelope.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final view = homeViewOf(s, today);
    final project = view.project;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Milego'),
        actions: [
          IconButton(
            tooltip: 'Réglages',
            onPressed: () => openScreen(context, const SettingsScreen()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (project != null)
              _ProjectTile(project, today)
            else
              OutlinedButton.icon(
                onPressed: () =>
                    openScreen(context, const CreateProjectScreen()),
                icon: const Icon(Icons.flag_outlined),
                label: const Text('Créer un projet'),
              ),
            const SizedBox(height: 12),
            _UnallocatedTile(view.unallocated),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => openScreen(context, const IncomeScreen()),
              icon: const Icon(Icons.south_west),
              label: const Text('Argent reçu'),
            ),
            const SizedBox(height: 16),
            Text('Enveloppes', style: Theme.of(context).textTheme.titleMedium),
            for (final line in view.envelopes)
              EnvelopeTile(
                line,
                onTap: () => line.flag == EnvelopeFlag.overspent
                    ? showOverspendSheet(context, line.envelope)
                    : openScreen(context, EnvelopeScreen(line.envelope.id)),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile(this.card, this.today);

  final ProjectCard card;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme.apply(
      bodyColor: colors.onPrimaryContainer,
      displayColor: colors.onPrimaryContainer,
    );
    final arrival = card.arrival;
    return Card.filled(
      color: colors.primaryContainer,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(card.name, style: text.titleMedium),
            const SizedBox(height: 8),
            if (card.status == ForecastStatus.onTrack && arrival != null) ...[
              Text('Arrivée estimée', style: text.bodyMedium),
              Text(formatDate(arrival, today: today), style: text.displaySmall),
              if (card.usesPlannedRate)
                Text(
                  'Estimation selon ta cotisation prévue',
                  style: text.bodyMedium,
                ),
            ] else
              Text(switch (card.status) {
                ForecastStatus.reached => 'Objectif atteint',
                ForecastStatus.inactive => 'En pause',
                _ => "Projet à l'arrêt",
              }, style: text.headlineSmall),
            const SizedBox(height: 16),
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: card.percent / 100,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                backgroundColor: colors.surface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${card.percent} % · ${formatFrancs(card.saved)} sur '
              '${formatFrancs(card.target)}',
              style: text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _UnallocatedTile extends StatelessWidget {
  const _UnallocatedTile(this.amount);

  final int amount;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openScreen(
          context,
          amount > 0
              ? const MoveMoneyScreen(from: Pocket.unallocated)
              : const IncomeScreen(),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text('À répartir', style: text.titleMedium),
                  Text(formatFrancs(amount), style: text.titleLarge),
                ],
              ),
              if (amount < 0)
                const Text('Ton prochain revenu comblera ce manque.'),
            ],
          ),
        ),
      ),
    );
  }
}

/// An envelope with what it allows today.
class EnvelopeTile extends StatelessWidget {
  const EnvelopeTile(this.line, {required this.onTap, super.key});

  final EnvelopeLine line;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final overspent = line.flag == EnvelopeFlag.overspent;
    final pace = line.pace ?? 0;

    Widget note(IconData icon, String label, Color color) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, style: text.bodyMedium?.copyWith(color: color)),
        ),
      ],
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 2,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(line.envelope.name, style: text.bodyLarge),
                  if (line.flag == EnvelopeFlag.fast)
                    note(
                      Icons.trending_up,
                      'part vite',
                      theme.colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
              if (overspent)
                note(
                  Icons.error_outline,
                  'il manque ${formatFrancs(-line.available)}',
                  theme.colorScheme.error,
                )
              else
                Text(
                  pace > 0
                      ? '${formatFrancs(pace)}/jour'
                      : formatFrancs(line.available),
                  style: text.titleMedium,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
