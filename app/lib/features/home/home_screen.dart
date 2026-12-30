import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/masking.dart';
import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../afford/afford_view.dart';
import '../afford/postponed_card.dart';
import '../backup/backup_card.dart';
import '../checkup/checkup_card.dart';
import '../coach/challenge_card.dart';
import '../coach/coach_card.dart';
import '../entry/overspend_sheet.dart';
import '../envelopes/envelope_screen.dart';
import '../envelopes/move_money_screen.dart';
import '../income/income_screen.dart';
import '../project/project_form.dart';
import '../project/project_tile.dart';
import '../settings/settings_screen.dart';
import 'home_view.dart';

/// Project first, then the money without a use, then each envelope.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({required this.onProject, super.key});

  /// Shows the project tab.
  final VoidCallback onProject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final view = homeViewOf(s, today);
    final project = view.project;
    final isMasked = s.settings.hidesAmounts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Milego'),
        actions: [
          IconButton(
            tooltip: isMasked
                ? 'Afficher les montants'
                : 'Masquer les montants',
            onPressed: () {
              final repository = ref.read(repositoryProvider);
              trySaving(context, () => repository.setHidesAmounts(!isMasked));
            },
            icon: Icon(
              isMasked
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Réglages',
            onPressed: () => openScreen(context, const SettingsScreen()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: AmountMask(
        isOn: isMasked,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final p in duePurchases(s, today)) PostponedCard(p),
              if (project != null)
                ProjectTile(project, today, onTap: onProject)
              else
                OutlinedButton.icon(
                  onPressed: () => openScreen(context, const ProjectForm()),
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
              Text(
                'Enveloppes',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final line in view.envelopes)
                EnvelopeTile(
                  line,
                  onTap: () => line.flag == EnvelopeFlag.overspent
                      ? showOverspendSheet(context, line.envelope)
                      : openScreen(context, EnvelopeScreen(line.envelope.id)),
                ),
              const ChallengeCard(),
              const CoachCard(),
              const CheckupCard(),
              const BackupCard(),
            ],
          ),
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
                  AmountText(formatFrancs(amount), style: text.titleLarge),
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
          child: AmountText(
            label,
            style: text.bodyMedium?.copyWith(color: color),
          ),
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
                AmountText(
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
