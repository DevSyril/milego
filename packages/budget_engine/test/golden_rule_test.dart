import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

void main() {
  test('solde total = somme des poches, après chaque opération', () {
    final random = Random(42);
    var n = 0;
    String newId() => 'm${n++}';
    var today = Day(2027, 1, 1);
    var closedThrough = Day(2026, 12, 31);

    Envelope env(String id, Leftover leftover, EnvelopePeriod period) =>
        Envelope(
            id: id,
            name: id,
            position: 0,
            createdOn: today,
            leftover: leftover,
            period: period,
            funding: PercentFunding(30));
    final envelopes = [
      env('food', Leftover.carryOver, EnvelopePeriod.month),
      env('fun', Leftover.toProject, EnvelopePeriod.month),
      env('taxi', Leftover.toUnallocated, EnvelopePeriod.week),
    ];
    final reserve =
        Reserve(id: 'rent', name: 'rent', target: 90000, due: Day(2027, 6, 15));
    final project = Project(
        id: 'moto',
        name: 'moto',
        target: 500000,
        plannedMonthly: 30000,
        createdOn: today,
        funding: FixedFunding(5000));
    final pockets = [
      Pocket.unallocated,
      for (final e in envelopes) e.pocket,
      reserve.pocket,
      project.pocket,
    ];

    var j = Journal(openBudget(available: 100000, on: today, newId: newId));
    var expected = 100000;
    final performed = <int>{};

    for (var step = 0; step < 1000; step++) {
      final pocket = pockets[random.nextInt(pockets.length)];
      final envelope = envelopes[random.nextInt(envelopes.length)];
      final amount = 1 + random.nextInt(20000);
      final op = random.nextInt(6);
      switch (op) {
        case 0:
          final proposal = proposeAllocation(
              income: amount,
              journal: j,
              envelopes: envelopes,
              reserves: [reserve],
              project: project,
              today: today,
              startDay: 1);
          j = j.adding(receiveIncome(
              income: amount,
              amounts: proposal.amounts,
              on: today,
              newId: newId));
          expect(j.balance(Pocket.unallocated), proposal.unallocatedAfter);
          expected += amount;
        case 1:
          j = j.adding(
              spend(from: pocket, amount: amount, on: today, newId: newId));
          expected -= amount;
        case 2:
          final to = pockets[random.nextInt(pockets.length)];
          final available = min(amount, j.balance(pocket));
          if (to == pocket || available <= 0) continue;
          j = j.adding(move(
              from: pocket,
              to: to,
              amount: available,
              journal: j,
              on: today,
              newId: newId));
        case 3:
          final plan = checkAffordability(
              price: amount,
              envelope: envelope,
              journal: j,
              project: project,
              today: today,
              startDay: 1);
          if (plan.verdict == Verdict.notNow) continue;
          j = j.adding(buy(
              plan: plan,
              envelope: envelope,
              project: project,
              on: today,
              newId: newId));
          expected -= amount;
        case 4:
          final actual = max(0, j.total + random.nextInt(4001) - 2000);
          j = j.adding(
              reconcile(actual: actual, journal: j, on: today, newId: newId));
          expected = actual;
        case 5:
          today = today.addDays(random.nextInt(10));
          final closing = closePeriods(
              envelopes: envelopes,
              project: project,
              journal: j,
              closedThrough: closedThrough,
              today: today,
              startDay: 1);
          closedThrough = today.addDays(-1);
          if (closing.isEmpty) continue;
          j = j.adding(closing);
      }
      performed.add(op);
      expect(pockets.map(j.balance).reduce((a, b) => a + b), expected,
          reason: 'step $step, operation $op');
      expect(j.total, expected, reason: 'step $step, operation $op');
    }
    expect(performed, {0, 1, 2, 3, 4, 5});
  });
}
