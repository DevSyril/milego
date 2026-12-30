import 'dart:math';

import 'day.dart';
import 'envelope_budget.dart';
import 'journal.dart';
import 'models.dart';

const _referenceWeeks = 4;
const _targetPercent = 80;

/// One week of spending less than usual in one envelope.
final class Challenge {
  const Challenge({
    required this.envelopeId,
    required this.week,
    required this.reference,
    required this.target,
  });

  final String envelopeId;
  final Period week;

  /// Average weekly spending before the challenge.
  final int reference;
  final int target;
}

/// Null when the envelope does not allow a challenge, or lacks four complete
/// weeks of data.
Challenge? proposeChallenge(Envelope e, Journal j, Day today) {
  if (e.essential || e.type == EnvelopeType.singlePayment) return null;
  final thisWeek = weekOf(today);
  final since = thisWeek.start.addDays(-7 * _referenceWeeks);
  if (e.createdOn > since) return null;

  final spent = j.spent(e.pocket, Period(since, thisWeek.start.addDays(-1)));
  final reference = spent ~/ _referenceWeeks;
  if (reference == 0) return null;
  return Challenge(
    envelopeId: e.id,
    week: today == thisWeek.start ? thisWeek : weekOf(thisWeek.end.addDays(1)),
    reference: reference,
    target: reference * _targetPercent ~/ 100,
  );
}

int challengeSavings(Challenge c, Journal j) =>
    max(0, c.reference - j.spent(Pocket.envelope(c.envelopeId), c.week));

/// What period closings already took out of the envelope since the challenge
/// began: its savings may have left that way.
int challengeSwept(Challenge c, Journal j) => j.movements
    .where((m) =>
        m.kind == MovementKind.closing &&
        m.from == Pocket.envelope(c.envelopeId) &&
        m.date >= c.week.start)
    .fold(0, (sum, m) => sum + m.amount);

/// The savings the envelope can really hand over to the project, without the
/// money already received for the next month nor what a closing already moved.
int challengeTransferable(
        Challenge c, Envelope e, Journal j, Day today, int startDay) =>
    max(
        0,
        min(challengeSavings(c, j) - challengeSwept(c, j),
            envelopeSpendable(e, j, today, startDay)));
