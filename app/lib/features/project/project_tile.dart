import 'package:budget_engine/budget_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/hourglass.dart';
import '../../core/layout.dart';
import '../../core/masking.dart';
import '../../core/milego_colors.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/pressable.dart';
import '../../core/stitch_track.dart';
import '../../core/theme.dart';
import 'project_view.dart';

/// The project on the home screen.
class ProjectTile extends StatelessWidget {
  const ProjectTile(this.card, this.today, {required this.onTap, super.key});

  final ProjectCard card;
  final Day today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    radius: Radii.panel,
    ink: MilegoColors.onPalm,
    child: Panel(
      color: MilegoColors.palm,
      radius: Radii.panel,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      child: ProjectStanding(card, today),
    ),
  );
}

/// The same place, before there is a project.
class NoProjectTile extends StatelessWidget {
  const NoProjectTile({required this.onCreate, this.text, super.key});

  final VoidCallback onCreate;
  final String? text;

  @override
  Widget build(BuildContext context) => Panel(
    color: MilegoColors.palm,
    radius: Radii.panel,
    padding: const EdgeInsets.all(22),
    child: NoProject(onCreate: onCreate),
  );
}

class NoProject extends StatelessWidget {
  const NoProject({required this.onCreate, this.text, super.key});

  final VoidCallback onCreate;
  final String? text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (text case final text?) ...[
        Text(
          text,
          style: context.text.bodyLarge!.copyWith(color: MilegoColors.onPalm),
        ),
        const SizedBox(height: 20),
      ],
      const StitchTrack(progress: 0),
      const SizedBox(height: 16),
      FilledButton(
        style: floodButtonStyle(),
        onPressed: onCreate,
        child: const Text('Créer un projet', textAlign: TextAlign.center),
      ),
    ],
  );
}

/// Where the project stands, at a glance, over the green flood.
class ProjectStanding extends StatelessWidget {
  const ProjectStanding(
    this.card,
    this.today, {
    this.isLarge = false,
    super.key,
  });

  final ProjectCard card;
  final Day today;

  /// In its own tab.
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    TextStyle on(TextStyle style) => style.copyWith(color: MilegoColors.onPalm);
    TextStyle soft(TextStyle style) =>
        style.copyWith(color: MilegoColors.softOnPalm);
    final arrival = card.arrival;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          card.name,
          style: on(
            isLarge
                ? text.titleLarge!.copyWith(fontWeight: FontWeight.w600)
                : text.titleSmall!,
          ),
        ),
        SizedBox(height: isLarge ? 2 : 10),
        if (card.deadline case final deadline?) ...[
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Date(
                      countdownText(deadline, today),
                      style: on(
                        deadline.daysSince(today) > 1
                            ? isLarge
                                  ? text.displayLarge!
                                  : context.moreText.dateL
                            : text.headlineSmall!,
                      ),
                    ),
                    Text(
                      countdownDetail(deadline, today),
                      style: soft(text.bodyMedium!),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Hourglass(elapsed: card.elapsed ?? 0, height: isLarge ? 72 : 60),
            ],
          ),
          const SizedBox(height: 8),
          Text(underCountdownText(card, today), style: on(text.bodyMedium!)),
        ] else if (card.status == ForecastStatus.onTrack &&
            arrival != null) ...[
          Text('Arrivée estimée', style: soft(text.bodyMedium!)),
          _Date(
            formatDate(arrival, today: today),
            style: on(
              arrival.year != today.year
                  ? context.moreText.dateWithYear
                  : isLarge
                  ? text.displayLarge!
                  : context.moreText.dateL,
            ),
          ),
          if (card.usesPlannedRate) ...[
            const SizedBox(height: 4),
            Text(
              'Estimation selon ta cotisation prévue',
              style: soft(text.bodySmall!),
            ),
          ],
        ] else
          LimitedTextScale(
            child: Text(switch (card.status) {
              ForecastStatus.reached => 'Objectif atteint',
              ForecastStatus.inactive => 'En pause',
              ForecastStatus.suspended => 'Suspendu',
              _ =>
                card.needsPlan
                    ? "Indique une cotisation pour voir ta date d'arrivée"
                    : "Projet à l'arrêt",
            }, style: on(text.headlineSmall!)),
          ),
        if (card.deadline == null &&
            card.status == ForecastStatus.suspended) ...[
          const SizedBox(height: 4),
          Text(resumeText(card, today), style: soft(text.bodyMedium!)),
        ],
        const SizedBox(height: 4),
        StitchTrack(
          progress: card.progress,
          stops: card.stops,
          height: isLarge ? 42 : 34,
          isPaused:
              card.status == ForecastStatus.inactive ||
              card.status == ForecastStatus.suspended,
        ),
        const SizedBox(height: 4),
        AmountText(
          '${card.percent} % · ${formatFrancs(card.saved)} sur '
          '${formatFrancs(card.target)}',
          style: on(text.bodyMedium!).copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _Date extends StatelessWidget {
  const _Date(this.date, {required this.style});

  final String date;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => BigText(
    child: AnimatedSwitcher(
      duration: Motion.of(context, Motion.short),
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [...previous, ?current],
      ),
      child: Text(date, key: ValueKey(date), style: style, maxLines: 1),
    ),
  );
}
