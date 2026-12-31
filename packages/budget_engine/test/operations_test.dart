import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

final today = Day(2027, 4, 1);
int _n = 0;
String newId() => 'm${_n++}';

Envelope env(String id,
        {Leftover leftover = Leftover.carryOver,
        EnvelopePeriod period = EnvelopePeriod.month}) =>
    Envelope(
        id: id,
        name: id,
        position: 0,
        createdOn: Day(2027, 1, 1),
        leftover: leftover,
        period: period);

Project project({ProjectStatus status = ProjectStatus.active}) => Project(
    id: 'moto',
    name: 'Moto',
    target: 210000,
    plannedMonthly: 30000,
    createdOn: Day(2027, 1, 1),
    status: status);

final fun = env('loisirs');
final moto = Pocket.project('moto');

/// Opens a budget and moves [amounts] out of the unallocated pocket.
Journal budget(int available, Map<Pocket, int> amounts, {Day? on}) {
  var j =
      Journal(openBudget(available: available, on: on ?? today, newId: newId));
  amounts.forEach((pocket, amount) {
    j = j.adding(move(
        from: Pocket.unallocated,
        to: pocket,
        amount: amount,
        journal: j,
        on: on ?? today,
        newId: newId));
  });
  return j;
}

List<Movement> close(Journal j, Envelope e, Day on,
        {Project? into, Day? closedThrough}) =>
    closePeriods(
        envelopes: [e],
        projectOn: (_) => into,
        journal: j,
        closedThrough: closedThrough ?? Day(2027, 3, 31),
        today: on,
        startDay: 1);

void main() {
  test("la note va au revenu, pas à ses répartitions", () {
    final movements = receiveIncome(
        income: 1000,
        amounts: {const Pocket.envelope('food'): 400},
        on: Day(2027, 4, 10),
        note: 'Vente',
        newId: (() {
          var i = 0;
          return () => 'n${i++}';
        })());
    expect(movements.map((m) => m.note), ['Vente', null]);
  });

  test('un revenu ne répartit que l\'argent disponible', () {
    List<Movement> receive(int shared, {int unallocated = 0}) => receiveIncome(
        income: 10000,
        unallocated: unallocated,
        amounts: {const Pocket.envelope('fun'): shared},
        on: Day(2027, 4, 1),
        newId: () => 'i$shared${_receive++}');
    expect(receive(10000), hasLength(2));
    expect(() => receive(10001), throwsArgumentError);
    expect(receive(12000, unallocated: 2000), hasLength(2));
    expect(() => receive(9000, unallocated: -2000), throwsArgumentError);
  });
  test('revenu réparti', () {
    final j = Journal(receiveIncome(
        income: 10000,
        amounts: {fun.pocket: 4000, moto: 0},
        on: today,
        newId: newId));
    expect(j.total, 10000);
    expect(j.balance(Pocket.unallocated), 6000);
    expect(j.balance(fun.pocket), 4000);
    expect(j.movements, hasLength(2));
  });
  test('répartition invalide refusée', () {
    List<Movement> receive(Map<Pocket, int> amounts) =>
        receiveIncome(income: 10000, amounts: amounts, on: today, newId: newId);
    expect(() => receive({fun.pocket: -1}), throwsArgumentError);
    expect(() => receive({Pocket.unallocated: 5}), throwsArgumentError);
  });
  test('dépassement couvert par le projet', () {
    var j = budget(20000, {fun.pocket: 3000, moto: 10000});
    j = j
        .adding(spend(from: fun.pocket, amount: 5000, on: today, newId: newId));
    expect(j.balance(fun.pocket), -2000);
    j = j.adding(move(
        from: moto,
        to: fun.pocket,
        amount: 2000,
        journal: j,
        on: today,
        newId: newId));
    expect(j.balance(fun.pocket), 0);
    expect(j.balance(moto), 8000);
    expect(j.spent(fun.pocket, weekOf(today)), 5000);
  });
  test('déplacement supérieur au solde refusé', () {
    final j = budget(20000, {fun.pocket: 3000});
    expect(
        () => move(
            from: fun.pocket,
            to: moto,
            amount: 3001,
            journal: j,
            on: today,
            newId: newId),
        throwsArgumentError);
  });

  group('achat', () {
    Affordability plan(Journal j, int price) => checkAffordability(
        price: price,
        envelope: fun,
        journal: j,
        project: project(),
        today: today,
        startDay: 1);
    final before = budget(98000, {fun.pocket: 5000, moto: 90000});

    test('complété par À répartir et le projet', () {
      final j = before.adding(buy(
          plan: plan(before, 20000),
          envelope: fun,
          project: project(),
          on: today,
          newId: newId));
      expect(j.balance(fun.pocket), 0);
      expect(j.balance(Pocket.unallocated), 0);
      expect(j.balance(moto), 78000);
      expect(j.spent(fun.pocket, weekOf(today)), 20000);
      expect(j.total, 78000);
    });
    test('refusé quand l\'argent manque', () {
      expect(
          () => buy(
              plan: plan(before, 100000),
              envelope: fun,
              project: project(),
              on: today,
              newId: newId),
          throwsArgumentError);
    });
  });

  group('faire le point', () {
    Journal settle(Journal j, int actual,
            [Map<Pocket, int> draws = const {}]) =>
        j.adding(reconcile(
            actual: actual, journal: j, draws: draws, on: today, newId: newId));

    test('dépenses non notées retirées de À répartir', () {
      final before = budget(50000, {fun.pocket: 42000});
      expect(reconciliationGap(before, 45000), -5000);
      final j = settle(before, 45000);
      expect(j.balance(Pocket.unallocated), 3000);
      expect(j.total, 45000);
      expect(j.spent(fun.pocket, weekOf(today)), 0);
    });
    test('« Plus tard » : À répartir devient négatif', () {
      final j = settle(budget(21000, {fun.pocket: 20000}), 16000);
      expect(j.balance(Pocket.unallocated), -4000);
    });
    test('reste pris dans une enveloppe', () {
      final j =
          settle(budget(21000, {fun.pocket: 20000}), 16000, {fun.pocket: 4000});
      expect(j.balance(Pocket.unallocated), 0);
      expect(j.balance(fun.pocket), 16000);
    });
    test('argent retrouvé', () {
      final j = settle(budget(21000, {fun.pocket: 20000}), 23000);
      expect(j.balance(Pocket.unallocated), 3000);
      expect(j.total, 23000);
    });
    test('aucun écart, aucun mouvement', () {
      final j = budget(21000, {fun.pocket: 20000});
      expect(settle(j, 21000).movements, hasLength(j.movements.length));
    });
    test('prélèvements invalides refusés', () {
      final j = budget(21000, {fun.pocket: 2000});
      expect(() => settle(j, 16000, {fun.pocket: 2001}), throwsArgumentError);
      expect(() => settle(j, 20000, {fun.pocket: 1500}), throwsArgumentError);
      expect(() => settle(j, 22000, {fun.pocket: 100}), throwsArgumentError);
      expect(() => settle(j, -1), throwsArgumentError);
    });
  });

  group('fin de période', () {
    final toProject = env('loisirs', leftover: Leftover.toProject);
    final j = budget(10000, {fun.pocket: 4000}, on: Day(2027, 4, 2));

    test('reste versé au projet, une seule fois', () {
      final closing = close(j, toProject, Day(2027, 5, 2), into: project());
      expect(closing.single.id, 'close:loisirs:2027-04-30');
      expect(closing.single.date, Day(2027, 4, 30));
      expect(closing.single.amount, 4000);
      expect(closing.single.to, moto);
      expect(
          close(j.adding(closing), toProject, Day(2027, 5, 2), into: project()),
          isEmpty);
    });
    test('période en cours laissée ouverte', () {
      expect(close(j, toProject, Day(2027, 4, 30), into: project()), isEmpty);
    });
    test('appli fermée deux mois', () {
      final later = j.adding(move(
          from: Pocket.unallocated,
          to: fun.pocket,
          amount: 3000,
          journal: j,
          on: Day(2027, 5, 10),
          newId: newId));
      final closing = close(later, toProject, Day(2027, 6, 2), into: project());
      expect([for (final m in closing) (m.date, m.amount)],
          [(Day(2027, 4, 30), 4000), (Day(2027, 5, 31), 3000)]);
    });
    test('périodes déjà traitées ignorées après un changement de réglage', () {
      expect(
          close(j, toProject, Day(2027, 5, 2),
              into: project(), closedThrough: Day(2027, 4, 30)),
          isEmpty);
    });
    test('report : aucun mouvement', () {
      expect(close(j, fun, Day(2027, 5, 2), into: project()), isEmpty);
    });
    test('remis dans À répartir, aussi sans projet actif', () {
      final back = env('loisirs', leftover: Leftover.toUnallocated);
      expect(close(j, back, Day(2027, 5, 2)).single.to, Pocket.unallocated);
      expect(
          close(j, toProject, Day(2027, 5, 2)).single.to, Pocket.unallocated);
      final paused = project(status: ProjectStatus.paused);
      expect(close(j, toProject, Day(2027, 5, 2), into: paused).single.to,
          Pocket.unallocated);
    });
    test('enveloppe hebdomadaire', () {
      final weekly = env('loisirs',
          leftover: Leftover.toProject, period: EnvelopePeriod.week);
      expect(close(j, weekly, Day(2027, 4, 12), into: project()).single.date,
          Day(2027, 4, 4));
    });
    test('solde négatif : aucun mouvement', () {
      final over = j.adding(
          spend(from: fun.pocket, amount: 9000, on: today, newId: newId));
      expect(close(over, toProject, Day(2027, 5, 2), into: project()), isEmpty);
    });
  });

  group('annuler une opération entière', () {
    test('achat complété par le projet', () {
      final before = budget(98000, {fun.pocket: 5000, moto: 90000});
      final purchase = buy(
          plan: checkAffordability(
              price: 20000,
              envelope: fun,
              journal: before,
              project: project(),
              today: today,
              startDay: 1),
          envelope: fun,
          project: project(),
          on: today,
          newId: newId);
      final expense =
          purchase.singleWhere((m) => m.kind == MovementKind.expense);
      final j = before.adding(purchase).removingOperation(expense.operationId);
      expect(j.balance(fun.pocket), 5000);
      expect(j.balance(Pocket.unallocated), 3000);
      expect(j.balance(moto), 90000);
    });
    test('revenu et sa répartition', () {
      final before = budget(1000, {});
      final income = receiveIncome(
          income: 10000,
          amounts: {fun.pocket: 4000, moto: 2000},
          on: today,
          newId: newId);
      final j =
          before.adding(income).removingOperation(income.first.operationId);
      expect(j.movements, hasLength(before.movements.length));
      expect(j.balance(Pocket.unallocated), 1000);
    });
    test('mouvement isolé, puis opération inconnue', () {
      final j = budget(1000, {});
      final e = spend(from: fun.pocket, amount: 5, on: today, newId: newId);
      expect(j.adding(e).removingOperation(e.single.operationId).total, 1000);
      expect(() => j.removingOperation('?'), throwsArgumentError);
    });
  });

  group('payer une réserve', () {
    Reserve reserve(Repeat repeat) => Reserve(
        id: 'r',
        name: 'Assurance',
        target: 90000,
        due: Day(2027, 4, 15),
        repeat: repeat);
    final pocket = Pocket.reserve('r');
    final j = budget(100000, {pocket: 90000});
    ReservePayment pay(int amount, {Repeat repeat = Repeat.none}) => payReserve(
        reserve: reserve(repeat),
        amount: amount,
        journal: j,
        on: today,
        newId: newId);

    test('ponctuelle : terminée, le reste revient dans À répartir', () {
      final payment = pay(85000);
      final after = j.adding(payment.movements);
      expect(payment.next, isNull);
      expect(after.balance(pocket), 0);
      expect(after.balance(Pocket.unallocated), 15000);
      expect(after.total, 15000);
      final undone =
          after.removingOperation(payment.movements.first.operationId);
      expect(undone.balance(pocket), 90000);
    });
    test('répétée : le reste sert à la prochaine échéance', () {
      final payment = pay(85000, repeat: Repeat.yearly);
      expect(payment.next!.due, Day(2028, 4, 15));
      expect(j.adding(payment.movements).balance(pocket), 5000);
    });
    test('solde insuffisant : à compléter avant de payer', () {
      expect(() => pay(90001), throwsArgumentError);
    });
  });

  group('openBudget avec répartition', () {
    var n = 0;
    String newId() => 'o${n++}';
    final rent = Pocket.envelope('rent');
    test('une ouverture et ses versements forment une opération', () {
      final j = Journal(openBudget(
          available: 100000,
          amounts: {rent: 40000},
          on: Day(2027, 4, 1),
          newId: newId));
      expect(j.movements.map((m) => m.kind),
          [MovementKind.opening, MovementKind.allocation]);
      expect(j.movements.map((m) => m.operationId).toSet(), hasLength(1));
      expect(j.balance(Pocket.unallocated), 60000);
      expect(j.balance(rent), 40000);
    });
    test('refuse de répartir plus que le disponible', () {
      expect(
          () => openBudget(
              available: 100,
              amounts: {rent: 101},
              on: Day(2027, 4, 1),
              newId: newId),
          throwsArgumentError);
    });
  });

  test('un remboursement peut être suivi d\'une cotisation', () {
    var n = 0;
    String newId() => 'r${n++}';
    final project = Project(
        id: 'p',
        name: 'p',
        target: 1000,
        plannedMonthly: 0,
        createdOn: Day(2027, 1, 1));
    final j = Journal([
      ...openBudget(
          available: 9000,
          amounts: {project.pocket: 5000},
          on: Day(2027, 1, 1),
          newId: newId),
      Movement(
          id: 'out',
          kind: MovementKind.transfer,
          date: Day(2027, 1, 2),
          amount: 2000,
          from: project.pocket,
          to: Pocket.unallocated),
    ]);
    List<Movement> repay(int contribution) => repayProject(
        project: project,
        from: Pocket.unallocated,
        amount: 2000,
        contribution: contribution,
        journal: j,
        on: Day(2027, 1, 3),
        newId: newId);
    final done = repay(1000);
    expect(done.map((m) => (m.amount, m.isRepayment)),
        [(2000, true), (1000, false)]);
    expect(done.map((m) => m.operationId).toSet(), hasLength(1));
    expect(() => repay(4001), throwsArgumentError);
  });
}

int _receive = 0;
