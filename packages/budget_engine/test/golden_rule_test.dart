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
              projects: [project],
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
              projectOn: (_) => project,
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

  test('règle d\'or : 300 suites de toutes les opérations', () {
    final performed = <String>{};
    for (var seed = 0; seed < 300; seed++) {
      final random = Random(seed);
      var n = 0;
      String newId() => 'm${n++}';
      var today = Day(2027, 1, 1);
      var reserve = Reserve(
          id: 'r',
          name: 'r',
          target: 30000,
          due: Day(2027, 3, 31),
          repeat: seed.isEven ? Repeat.quarterly : Repeat.none);
      final fun = Envelope(
          id: 'fun', name: 'fun', position: 0, createdOn: Day(2026, 1, 1));
      final project = Project(
          id: 'moto',
          name: 'moto',
          target: 500000,
          plannedMonthly: 30000,
          createdOn: Day(2027, 1, 1));
      final pockets = [
        Pocket.unallocated,
        fun.pocket,
        reserve.pocket,
        project.pocket
      ];
      var j = Journal(openBudget(available: 100000, on: today, newId: newId));
      var expected = 100000;

      for (var step = 0; step < 40; step++) {
        final from = pockets[random.nextInt(4)];
        final amount = 1 + random.nextInt(15000);
        final held = j.balance(from);
        String? done;
        void add(String name, List<Movement> movements, int change) {
          if (movements.isEmpty) return;
          j = j.adding(movements);
          expected += change;
          done = name;
        }

        switch (random.nextInt(11)) {
          case 0:
            add(
                'income',
                receiveIncome(
                    income: amount,
                    amounts: {fun.pocket: amount ~/ 2, reserve.pocket: 1},
                    on: today,
                    newId: newId),
                amount);
          case 1:
            add(
                'spend',
                spend(from: from, amount: amount, on: today, newId: newId),
                -amount);
          case 2:
            final to = pockets[random.nextInt(4)];
            if (to != from && held > 0) {
              add(
                  'move',
                  move(
                      from: from,
                      to: to,
                      amount: min(amount, held),
                      journal: j,
                      on: today,
                      newId: newId),
                  0);
            }
          case 3:
            final open = min(repayable(project, j), held);
            if (from != project.pocket && open > 0) {
              add(
                  'repay',
                  repayProject(
                      project: project,
                      from: from,
                      amount: open,
                      journal: j,
                      on: today,
                      newId: newId),
                  0);
            }
          case 4:
            final saved = j.balance(reserve.pocket);
            if (saved > 0) {
              final paid = min(saved, amount);
              final payment = payReserve(
                  reserve: reserve,
                  amount: paid,
                  journal: j,
                  on: today,
                  newId: newId);
              add('reserve', payment.movements, -paid);
              reserve = payment.next ?? reserve;
            }
          case 5:
            final saved = j.balance(project.pocket);
            if (saved > 0) {
              final paid = min(saved, amount);
              add(
                  'finish',
                  finishProject(
                      project: project,
                      paid: paid,
                      journal: j,
                      on: today,
                      newId: newId),
                  -paid);
            }
          case 6:
            final c = proposeChallenge(fun, j, today);
            if (c != null) {
              today = c.week.end.addDays(1);
              add(
                  'challenge',
                  settleChallenge(
                      challenge: c,
                      envelope: fun,
                      startDay: 1,
                      project: project,
                      journal: j,
                      today: today,
                      newId: newId),
                  0);
            }
          case 7:
            final actual = max(0, j.total + random.nextInt(4001) - 2000);
            final change = actual - j.total;
            add(
                'reconcile',
                reconcile(actual: actual, journal: j, on: today, newId: newId),
                change);
          case 8:
            final expenses = j.movements
                .where((m) => m.kind == MovementKind.expense)
                .toList();
            if (expenses.isNotEmpty) {
              final m = expenses[random.nextInt(expenses.length)];
              j = j.replacing(Movement(
                  id: m.id,
                  kind: m.kind,
                  date: m.date,
                  amount: amount,
                  from: from,
                  operationId: m.operationId));
              expected += m.amount - amount;
              done = 'edit';
            }
          case 10:
            // Leave something, close the period, then remember an expense.
            if (j.balance(fun.pocket) > 0) {
              final closing = Movement(
                  id: newId(),
                  kind: MovementKind.closing,
                  date: today,
                  amount: j.balance(fun.pocket),
                  from: fun.pocket,
                  to: random.nextBool() ? project.pocket : Pocket.unallocated);
              j = j.adding([closing]);
              final late = spend(
                      from: fun.pocket, amount: amount, on: today, newId: newId)
                  .single;
              for (final c in correctClosings(late, j)) {
                final after = c.after;
                j = after == null
                    ? j.removing(c.before.id)
                    : j.replacing(after);
              }
              add('late', [late], -amount);
            }
          case 9:
            final m = j.movements[random.nextInt(j.movements.length)];
            for (final r
                in j.movements.where((o) => o.operationId == m.operationId)) {
              if (r.from == null) expected -= r.amount;
              if (r.to == null) expected += r.amount;
            }
            j = j.removingOperation(m.operationId);
            done = 'remove';
        }
        today = today.addDays(random.nextInt(5));
        if (done == null) continue;
        performed.add(done!);
        final sum = pockets.map(j.balance).reduce((a, b) => a + b);
        expect((sum, j.total), (expected, expected),
            reason: 'seed $seed, step $step, $done');
        if (j.movements.isEmpty) break;
      }
    }
    expect(performed, {
      'income', 'spend', 'move', 'repay', 'reserve', 'finish', //
      'challenge', 'reconcile', 'edit', 'remove', 'late',
    });
  });
}
