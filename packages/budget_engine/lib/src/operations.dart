import 'dart:math';

import 'affordability.dart';
import 'challenge.dart';
import 'day.dart';
import 'envelope_budget.dart';
import 'journal.dart';
import 'models.dart';

typedef NewId = String Function();

/// The money available on the first day, with [amounts] shared out like an
/// income.
List<Movement> openBudget({
  required int available,
  Map<Pocket, int> amounts = const {},
  required Day on,
  required NewId newId,
}) {
  if (amounts.values.fold(0, (sum, a) => sum + a) > available) {
    throw ArgumentError('More is shared out than what is available');
  }
  if (available == 0) return [];
  final id = newId();
  return [
    Movement(
        id: id,
        kind: MovementKind.opening,
        date: on,
        amount: available,
        to: Pocket.unallocated),
    ..._allocate(amounts, on, null, id, newId),
  ];
}

/// Records [income], then sends each of [amounts] to its pocket. Set
/// [fundsFrom] when the money is meant for a budget month not started yet.
///
/// [unallocated] is what the unallocated pocket holds before the income: a
/// debt has to be filled first.
List<Movement> receiveIncome({
  required int income,
  int unallocated = 0,
  required Map<Pocket, int> amounts,
  required Day on,
  Day? fundsFrom,
  String? note,
  required NewId newId,
}) {
  if (amounts.values.fold(0, (sum, a) => sum + a) >
      max(0, income + unallocated)) {
    throw ArgumentError('More is shared out than what is available');
  }
  final id = newId();
  return [
    Movement(
        id: id,
        kind: MovementKind.income,
        date: on,
        amount: income,
        to: Pocket.unallocated,
        note: note),
    ..._allocate(amounts, on, fundsFrom, id, newId),
  ];
}

Iterable<Movement> _allocate(Map<Pocket, int> amounts, Day on, Day? fundsFrom,
        String operationId, NewId newId) =>
    [
      for (final MapEntry(key: pocket, value: amount) in amounts.entries)
        if (amount != 0)
          Movement(
              id: newId(),
              kind: MovementKind.allocation,
              date: on,
              fundsFrom: fundsFrom,
              amount: amount,
              from: Pocket.unallocated,
              to: pocket,
              operationId: operationId),
    ];

/// Records an expense. The pocket may become negative until it is covered.
List<Movement> spend({
  required Pocket from,
  required int amount,
  required Day on,
  String? note,
  required NewId newId,
}) =>
    [
      Movement(
          id: newId(),
          kind: MovementKind.expense,
          date: on,
          amount: amount,
          from: from,
          note: note),
    ];

/// Moves money the [from] pocket really has.
List<Movement> move({
  required Pocket from,
  required Pocket to,
  required int amount,
  required Journal journal,
  required Day on,
  required NewId newId,
}) {
  _requireAvailable(journal, from, amount);
  return [_transfer(newId(), from, to, amount, on)];
}

/// How much of the money withdrawn from the project was not put back.
int repayable(Project project, Journal j) {
  final pocket = project.pocket;
  final open = j.movements.fold(0, (sum, m) {
    if (m.from == pocket) return sum + m.amount;
    return m.to == pocket && m.isRepayment ? sum - m.amount : sum;
  });
  return open < 0 ? 0 : open;
}

/// Puts withdrawn money back into the project, without counting it as saving.
/// Anything beyond what was withdrawn goes in [contribution].
List<Movement> repayProject({
  required Project project,
  required Pocket from,
  required int amount,
  int contribution = 0,
  required Journal journal,
  required Day on,
  required NewId newId,
}) {
  _requireAvailable(journal, from, amount + contribution);
  if (amount > repayable(project, journal)) {
    throw ArgumentError('More than what was withdrawn from the project');
  }
  final id = newId();
  return [
    Movement(
        id: id,
        kind: MovementKind.transfer,
        date: on,
        amount: amount,
        from: from,
        to: project.pocket,
        isRepayment: true),
    if (contribution > 0)
      _transfer(newId(), from, project.pocket, contribution, on,
          operationId: id),
  ];
}

/// Tops the envelope up as planned, then records one expense.
List<Movement> buy({
  required Affordability plan,
  required Envelope envelope,
  Project? project,
  required Day on,
  String? note,
  required NewId newId,
}) {
  if (plan.verdict == Verdict.notNow) {
    throw ArgumentError('There is not enough money for this purchase');
  }
  if (plan.fromProject > 0 && project == null) {
    throw ArgumentError('This purchase needs the project');
  }
  final pocket = envelope.pocket;
  final id = newId();
  return [
    if (plan.fromUnallocated > 0)
      _transfer(newId(), Pocket.unallocated, pocket, plan.fromUnallocated, on,
          operationId: id),
    if (plan.fromProject > 0)
      _transfer(newId(), project!.pocket, pocket, plan.fromProject, on,
          operationId: id),
    ...spend(
        from: pocket, amount: plan.price, on: on, note: note, newId: () => id),
  ];
}

final class ReservePayment {
  const ReservePayment(this.movements, this.next);

  final List<Movement> movements;

  /// Replaces the paid reserve. Null when it does not repeat: the reserve is
  /// then empty and must no longer be fed.
  final Reserve? next;
}

/// Pays the expense a reserve was made for. Money left over goes back to the
/// unallocated pocket, or stays for the next due date when it repeats.
ReservePayment payReserve({
  required Reserve reserve,
  required int amount,
  required Journal journal,
  required Day on,
  String? note,
  required NewId newId,
}) {
  _requireAvailable(journal, reserve.pocket, amount);
  final next = reserve.next();
  final left = journal.balance(reserve.pocket) - amount;
  final payment = spend(
      from: reserve.pocket, amount: amount, on: on, note: note, newId: newId);
  return ReservePayment([
    ...payment,
    if (next == null && left > 0)
      _transfer(newId(), reserve.pocket, Pocket.unallocated, left, on,
          operationId: payment.single.operationId),
  ], next);
}

/// Empties a finished project: what was [paid] is an expense, the rest goes
/// back to the unallocated pocket.
List<Movement> finishProject({
  required Project project,
  required int paid,
  required Journal journal,
  required Day on,
  required NewId newId,
}) {
  final held = journal.balance(project.pocket);
  if (paid < 0 || paid > held && paid > 0) {
    throw ArgumentError.value(paid, 'paid', 'not in the project');
  }
  final id = newId();
  final left = held - paid;
  return [
    if (paid > 0)
      ...spend(from: project.pocket, amount: paid, on: on, newId: () => id),
    if (left > 0)
      _transfer(
          paid > 0 ? newId() : id, project.pocket, Pocket.unallocated, left, on,
          operationId: id),
  ];
}

/// Sends what a finished [challenge] saved to the project. Empty when nothing
/// can be sent.
List<Movement> settleChallenge({
  required Challenge challenge,
  required Envelope envelope,
  required Project project,
  required Journal journal,
  required Day today,
  required int startDay,
  required NewId newId,
}) {
  if (today <= challenge.week.end) {
    throw StateError('The challenge is not over');
  }
  final amount =
      challengeTransferable(challenge, envelope, journal, today, startDay);
  if (amount == 0) return [];
  return move(
      from: envelope.pocket,
      to: project.pocket,
      amount: amount,
      journal: journal,
      on: today,
      newId: newId);
}

/// Real money minus recorded money: negative when expenses were forgotten.
int reconciliationGap(Journal j, int actual) => actual - j.total;

/// Aligns the budget with the [actual] money. Missing money is taken from
/// [draws], then from the unallocated pocket, which may become negative.
List<Movement> reconcile({
  required int actual,
  required Journal journal,
  Map<Pocket, int> draws = const {},
  required Day on,
  required NewId newId,
}) {
  if (actual < 0) {
    throw ArgumentError.value(actual, 'actual', 'must not be negative');
  }
  final gap = reconciliationGap(journal, actual);
  final drawn = draws.values.fold(0, (sum, a) => sum + a);
  if (drawn > (gap < 0 ? -gap : 0)) {
    throw ArgumentError('Draws exceed the missing money');
  }
  draws.forEach((pocket, amount) => _requireAvailable(journal, pocket, amount));

  String? operationId;
  Movement adjust(int amount, {Pocket? from, Pocket? to}) {
    final id = newId();
    operationId ??= id;
    return Movement(
        id: id,
        kind: MovementKind.adjustment,
        date: on,
        amount: amount,
        from: from,
        to: to,
        operationId: operationId);
  }

  return [
    if (gap > 0) adjust(gap, to: Pocket.unallocated),
    for (final MapEntry(key: pocket, value: amount) in draws.entries)
      adjust(amount, from: pocket),
    if (-gap > drawn) adjust(-gap - drawn, from: Pocket.unallocated),
  ];
}

/// Handles what is left in each envelope for every period that ended after
/// [closedThrough] and before [today], oldest first. [projectOn] is the main
/// project on the last day of a period.
///
/// Movement ids are derived from the period, so a period is closed once.
List<Movement> closePeriods({
  required List<Envelope> envelopes,
  Project? Function(Day end)? projectOn,
  required Journal journal,
  required Day closedThrough,
  required Day today,
  required int startDay,
}) {
  final ended = <(Day, Envelope)>[];
  for (final e in envelopes) {
    if (e.leftover == Leftover.carryOver) continue;
    final next = closedThrough.addDays(1);
    var period = e.periodOf(next > e.createdOn ? next : e.createdOn, startDay);
    while (period.end < today) {
      ended.add((period.end, e));
      period = e.periodOf(period.end.addDays(1), startDay);
    }
  }
  ended.sort((a, b) => a.$1.compareTo(b.$1));

  final known = {for (final m in journal.movements) m.id};
  final closings = <Movement>[];
  var current = journal;
  for (final (end, e) in ended) {
    final id = 'close:${e.id}:$end';
    final left = envelopeAvailable(e, current, end, startDay);
    if (left <= 0 || known.contains(id)) continue;
    final project = projectOn?.call(end);
    final toProject = e.leftover == Leftover.toProject &&
        project != null &&
        project.isRunningOn(end);
    final closing = Movement(
        id: id,
        kind: MovementKind.closing,
        date: end,
        amount: left,
        from: e.pocket,
        to: toProject ? project.pocket : Pocket.unallocated);
    closings.add(closing);
    current = current.adding([closing]);
  }
  return closings;
}

/// A closing to rewrite because an expense of its period was forgotten.
final class ClosingCorrection {
  const ClosingCorrection(this.before, this.after);

  final Movement before;

  /// Null when the closing has nothing left to move.
  final Movement? after;

  int get returned => before.amount - (after?.amount ?? 0);
}

/// What the closings of a period would have been with [expense], which is not
/// in [journal] yet. The money comes back from where the closing had sent it,
/// as long as it is still there.
List<ClosingCorrection> correctClosings(Movement expense, Journal journal) {
  final closings = journal.movements
      .where((m) =>
          m.kind == MovementKind.closing &&
          m.from == expense.from &&
          m.date >= expense.date)
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date));

  final corrections = <ClosingCorrection>[];
  final held = <Pocket, int>{};
  var missing = expense.amount;
  for (final m in closings) {
    final to = m.to!;
    final there = held[to] ??= max(0, journal.balance(to));
    final returned = min(missing, min(m.amount, there));
    if (returned == 0) continue;
    held[to] = there - returned;
    missing -= returned;
    corrections.add(ClosingCorrection(
        m,
        returned == m.amount
            ? null
            : Movement(
                id: m.id,
                kind: m.kind,
                date: m.date,
                amount: m.amount - returned,
                from: m.from,
                to: m.to,
                operationId: m.operationId)));
  }
  return corrections;
}

Movement _transfer(String id, Pocket from, Pocket to, int amount, Day on,
        {String? operationId}) =>
    Movement(
        id: id,
        kind: MovementKind.transfer,
        date: on,
        amount: amount,
        from: from,
        to: to,
        operationId: operationId);

void _requireAvailable(Journal j, Pocket pocket, int amount) {
  if (amount <= 0) {
    throw ArgumentError.value(amount, 'amount', 'must be positive');
  }
  if (amount > j.balance(pocket)) {
    throw ArgumentError('$pocket does not hold enough money');
  }
}
