import 'package:budget_engine/budget_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/masking.dart';
import '../../core/money.dart';
import 'project_view.dart';

/// Where the project stands, at a glance.
class ProjectTile extends StatelessWidget {
  const ProjectTile(this.card, this.today, {this.onTap, super.key});

  final ProjectCard card;
  final Day today;
  final VoidCallback? onTap;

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
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(card.name, style: text.titleMedium),
              const SizedBox(height: 8),
              if (card.status == ForecastStatus.onTrack && arrival != null) ...[
                Text('Arrivée estimée', style: text.bodyMedium),
                Text(
                  formatDate(arrival, today: today),
                  style: text.displaySmall,
                ),
                if (card.usesPlannedRate)
                  Text(
                    'Estimation selon ta cotisation prévue',
                    style: text.bodyMedium,
                  ),
              ] else
                Text(switch (card.status) {
                  ForecastStatus.reached => 'Objectif atteint',
                  ForecastStatus.inactive => 'En pause',
                  _ =>
                    card.needsPlan
                        ? "Indique une cotisation pour voir ta date d'arrivée"
                        : "Projet à l'arrêt",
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
              AmountText(
                '${card.percent} % · ${formatFrancs(card.saved)} sur '
                '${formatFrancs(card.target)}',
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
