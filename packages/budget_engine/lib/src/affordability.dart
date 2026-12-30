import 'dart:math';

import 'day.dart';
import 'journal.dart';
import 'models.dart';
import 'project_forecast.dart';

enum Verdict { yes, yesWithTradeoff, delaysProject, notNow }

/// The answer to "can I afford it?", with where the money would come from.
final class Affordability {
  const Affordability({
    required this.verdict,
    required this.fromEnvelope,
    required this.fromUnallocated,
    required this.fromProject,
    required this.missing,
    required this.envelopeAfter,
    this.paceAfter,
    this.projectDelayDays,
  });

  final Verdict verdict;
  final int fromEnvelope;
  final int fromUnallocated;
  final int fromProject;
  final int missing;
  final int envelopeAfter;

  /// Null for a single payment envelope.
  final int? paceAfter;

  /// Null when the project is untouched or has no pace.
  final int? projectDelayDays;

  int get price => fromEnvelope + fromUnallocated + fromProject + missing;
}

/// Covers [price] with the envelope, then the unallocated money, then the
/// project. Reserves are never used.
Affordability checkAffordability({
  required int price,
  required Envelope envelope,
  required Journal journal,
  Project? project,
  required Day today,
  required int startDay,
}) {
  if (price <= 0) {
    throw ArgumentError.value(price, 'price', 'must be positive');
  }
  int missing = price;
  int take(Pocket pocket) {
    final taken = min(missing, max(0, journal.balance(pocket)));
    missing -= taken;
    return taken;
  }

  final fromEnvelope = take(envelope.pocket);
  final fromUnallocated = take(Pocket.unallocated);
  final fromProject = project == null ? 0 : take(project.pocket);
  final envelopeAfter = journal.balance(envelope.pocket) - fromEnvelope;

  return Affordability(
    verdict: missing > 0
        ? Verdict.notNow
        : fromProject > 0
            ? Verdict.delaysProject
            : fromUnallocated > 0
                ? Verdict.yesWithTradeoff
                : Verdict.yes,
    fromEnvelope: fromEnvelope,
    fromUnallocated: fromUnallocated,
    fromProject: fromProject,
    missing: missing,
    envelopeAfter: envelopeAfter,
    paceAfter: dailyPace(envelope, envelopeAfter, today, startDay),
    projectDelayDays: project == null || fromProject == 0
        ? null
        : forecastProject(project, journal, today).daysLost(fromProject),
  );
}
