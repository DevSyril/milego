import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

int _n = 0;
String newId() => 'm${_n++}';

Envelope env(
  String id, {
  Funding? funding,
  EnvelopePeriod period = EnvelopePeriod.month,
  EnvelopeType type = EnvelopeType.daily,
  Leftover leftover = Leftover.carryOver,
  Day? createdOn,
}) =>
    Envelope(
      id: id,
      name: id,
      position: 0,
      createdOn: createdOn ?? Day(2027, 1, 1),
      period: period,
      type: type,
      leftover: leftover,
      funding: funding,
    );

final taxi = env(
  'taxi',
  funding: FixedFunding(10000),
  period: EnvelopePeriod.week,
);
final rent = env(
  'rent',
  funding: FixedFunding(40000),
  type: EnvelopeType.singlePayment,
);
final empty = Journal([]);

AllocationProposal propose(
  Journal j,
  int income,
  Day on, {
  List<Envelope> envelopes = const [],
  List<Reserve> reserves = const [],
  bool forNextMonth = false,
}) =>
    proposeAllocation(
      income: income,
      journal: j,
      envelopes: envelopes,
      reserves: reserves,
      today: on,
      startDay: 1,
      forNextMonth: forNextMonth,
    );

/// Receives [income] and accepts the proposal as is.
Journal earn(
  Journal j,
  int income,
  Day on, {
  List<Envelope> envelopes = const [],
  List<Reserve> reserves = const [],
  bool forNextMonth = false,
}) =>
    j.adding(
      receiveIncome(
        income: income,
        amounts: propose(
          j,
          income,
          on,
          envelopes: envelopes,
          reserves: reserves,
          forNextMonth: forNextMonth,
        ).amounts,
        on: on,
        fundsFrom: forNextMonth ? nextBudgetMonth(on, 1).start : null,
        newId: newId,
      ),
    );

Journal buyFrom(Journal j, Envelope e, int amount, Day on) =>
    j.adding(spend(from: e.pocket, amount: amount, on: on, newId: newId));

int available(Envelope e, Journal j, Day on) => envelopeAvailable(e, j, on, 1);

List<Movement> close(Journal j, Envelope e, Day closedThrough, Day today) =>
    closePeriods(
      envelopes: [e],
      journal: j,
      closedThrough: closedThrough,
      today: today,
      startDay: 1,
    );

void main() {
  group('enveloppe hebdomadaire', () {
    // Weeks of April 2027 start on the 5th, 12th, 19th and 26th.
    final april = earn(empty, 100000, Day(2027, 4, 1), envelopes: [taxi]);

    test('montant fixe par semaine, pour les semaines du mois', () {
      expect(april.balance(taxi.pocket), 40000);
    });
    test('une semaine à la fois', () {
      expect(available(taxi, april, Day(2027, 4, 5)), 10000);
      expect(dailyPace(taxi, 10000, Day(2027, 4, 5), 1), 1400);
      final j = buyFrom(april, taxi, 4000, Day(2027, 4, 6));
      expect(available(taxi, j, Day(2027, 4, 6)), 6000);
      expect(available(taxi, j, Day(2027, 4, 12)), 12000);
    });
    test('semaine dépassée : le reste du mois absorbe', () {
      final j = buyFrom(april, taxi, 13000, Day(2027, 4, 6));
      expect(available(taxi, j, Day(2027, 4, 7)), -3000);
      expect(available(taxi, j, Day(2027, 4, 12)), 9000);
    });
    test('l\'argent du nouveau mois attend le premier lundi', () {
      expect(available(taxi, april, Day(2027, 4, 1)), 0);
    });
    test('créée en cours de semaine : cette semaine compte', () {
      final late = env(
        'taxi',
        funding: FixedFunding(10000),
        period: EnvelopePeriod.week,
        createdOn: Day(2027, 4, 1),
      );
      final j = earn(empty, 100000, Day(2027, 4, 1), envelopes: [late]);
      expect(j.balance(late.pocket), 50000);
      expect(available(late, j, Day(2027, 4, 1)), 10000);
    });
    test('second revenu : rien de plus si le mois est versé', () {
      final j = buyFrom(april, taxi, 20000, Day(2027, 4, 12));
      expect(
        propose(j, 5000, Day(2027, 4, 20), envelopes: [taxi]).amounts,
        isEmpty,
      );
    });
    test('premier revenu tardif : semaines restantes seulement', () {
      expect(
        propose(empty, 100000, Day(2027, 4, 25), envelopes: [taxi]).amounts,
        {taxi.pocket: 20000},
      );
    });
    test('revenu partiel, puis complément', () {
      final j = earn(empty, 20000, Day(2027, 4, 5), envelopes: [taxi]);
      expect(available(taxi, j, Day(2027, 4, 5)), 5000);
      expect(
        propose(j, 50000, Day(2027, 4, 19), envelopes: [taxi]).amounts,
        {taxi.pocket: 20000},
      );
    });
    test('pourcentage : partagé entre les semaines', () {
      final share = env(
        'taxi',
        funding: PercentFunding(40),
        period: EnvelopePeriod.week,
      );
      final j = earn(empty, 100000, Day(2027, 4, 5), envelopes: [share]);
      expect(available(share, j, Day(2027, 4, 5)), 10000);
    });
    test('remplie à la main : tout est pour cette semaine', () {
      final manual = env('taxi', period: EnvelopePeriod.week);
      final j = earn(empty, 5000, Day(2027, 4, 5)).adding([
        Movement(
          id: 'manual',
          kind: MovementKind.transfer,
          date: Day(2027, 4, 5),
          amount: 5000,
          from: Pocket.unallocated,
          to: manual.pocket,
        ),
      ]);
      expect(available(manual, j, Day(2027, 4, 5)), 5000);
    });
    test('fin de semaine : seul le reste de la semaine est rendu', () {
      final back = env(
        'taxi',
        funding: FixedFunding(10000),
        period: EnvelopePeriod.week,
        leftover: Leftover.toUnallocated,
      );
      final j = buyFrom(april, back, 4000, Day(2027, 4, 6));
      final closing = close(j, back, Day(2027, 4, 4), Day(2027, 4, 19));
      expect(
        [for (final m in closing) (m.date, m.amount)],
        [(Day(2027, 4, 11), 6000), (Day(2027, 4, 18), 10000)],
      );
      final after = j.adding(closing);
      expect(available(back, after, Day(2027, 4, 19)), 10000);
      expect(
        propose(after, 5000, Day(2027, 4, 19), envelopes: [back]).amounts,
        isEmpty,
        reason: 'returned money is not funded again',
      );
    });
    test('« Je peux me l\'offrir ? » : rythme de la semaine', () {
      final a = checkAffordability(
        price: 3000,
        envelope: taxi,
        journal: april,
        today: Day(2027, 4, 5),
        startDay: 1,
      );
      expect(a.verdict, Verdict.yes);
      expect(a.paceAfter, 1000);
      expect(a.envelopeAfter, 37000);
    });
    test('coach : la semaine entière dépensée le lundi', () {
      final j = buyFrom(april, taxi, 10000, Day(2027, 4, 5));
      final advice = evaluateRules(
        journal: j,
        envelopes: [taxi],
        reserves: [],
        today: Day(2027, 4, 5),
        startDay: 1,
      );
      expect(advice.single.key, 'fastEnvelope:taxi');
      expect(advice.single.amount, 0);
    });
  });

  group('salaire reçu en avance', () {
    final fun = env(
      'fun',
      funding: PercentFunding(50),
      leftover: Leftover.toUnallocated,
    );
    final april = earn(
      empty,
      50000,
      Day(2027, 4, 1),
      envelopes: [rent, fun],
    );
    final paid = buyFrom(april, rent, 40000, Day(2027, 4, 2));
    final early = Day(2027, 4, 29);
    final j = earn(
      paid,
      100000,
      early,
      envelopes: [rent, fun],
      forNextMonth: true,
    );

    test('proposé dans les 5 derniers jours du mois', () {
      expect(canFundNextMonth(Day(2027, 4, 25), 1), isFalse);
      expect(canFundNextMonth(Day(2027, 4, 26), 1), isTrue);
      expect(canFundNextMonth(Day(2027, 5, 1), 1), isFalse);
      expect(nextBudgetMonth(early, 1).start, Day(2027, 5, 1));
    });
    test('refusé plus tôt', () {
      expect(
        () => propose(empty, 1000, Day(2027, 4, 25), forNextMonth: true),
        throwsArgumentError,
      );
    });
    test('le loyer du mois suivant est proposé', () {
      expect(propose(paid, 100000, early, envelopes: [rent]).amounts, isEmpty);
      expect(j.balance(rent.pocket), 40000);
    });
    test('puis plus demandé une fois le mois commencé', () {
      expect(
        propose(j, 1000, Day(2027, 5, 10), envelopes: [rent]).amounts,
        isEmpty,
      );
    });
    test('l\'argent de mai n\'augmente pas le rythme d\'avril', () {
      expect(j.balance(fun.pocket), 35000);
      expect(available(fun, j, early), 5000);
      expect(available(fun, j, Day(2027, 5, 1)), 35000);
    });
    test('ni n\'est rendu à la fin d\'avril', () {
      final closing = close(j, fun, Day(2027, 3, 31), Day(2027, 5, 1));
      expect(closing.single.amount, 5000);
      final after = j.adding(closing);
      expect(available(fun, after, Day(2027, 5, 1)), 30000);
    });
    test('« Je peux me l\'offrir ? » n\'entame pas le mois suivant', () {
      final a = checkAffordability(
        price: 6000,
        envelope: fun,
        journal: j,
        today: early,
        startDay: 1,
      );
      expect(a.fromEnvelope, 5000);
      expect(a.fromUnallocated, 1000);
    });
    test('enveloppe hebdomadaire : semaines de mai', () {
      final w = earn(
        empty,
        100000,
        early,
        envelopes: [taxi],
        forNextMonth: true,
      );
      // Mondays of May: 3, 10, 17, 24 and 31.
      expect(w.balance(taxi.pocket), 50000);
      expect(available(taxi, w, early), 0);
      expect(available(taxi, w, Day(2027, 5, 1)), 0);
      expect(available(taxi, w, Day(2027, 5, 3)), 10000);
    });
    test('réserve : part de mai versée une seule fois', () {
      final reserve = Reserve(
        id: 'r',
        name: 'r',
        target: 90000,
        due: Day(2027, 6, 15),
      );
      final r = earn(
        empty,
        100000,
        early,
        reserves: [reserve],
        forNextMonth: true,
      );
      expect(r.balance(reserve.pocket), 45000);
      expect(reserveMonthlyShare(reserve, r, Day(2027, 5, 10), 1), 45000);
      expect(reserveDue(reserve, r, Day(2027, 5, 10), 1), 0);
      expect(reserveDue(reserve, r, Day(2027, 6, 10), 1), 45000);
    });
  });

  group('argent remis dans le projet', () {
    final project = Project(
      id: 'moto',
      name: 'Moto',
      target: 210000,
      plannedMonthly: 30000,
      createdOn: Day(2027, 1, 1),
    );
    Movement put(int amount, Day on) => Movement(
          id: newId(),
          kind: MovementKind.transfer,
          date: on,
          amount: amount,
          from: Pocket.unallocated,
          to: project.pocket,
        );
    final saved = Journal([
      Movement(
        id: 'open',
        kind: MovementKind.opening,
        date: Day(2027, 1, 1),
        amount: 200000,
        to: Pocket.unallocated,
      ),
      for (var m = 1; m <= 3; m++) put(30000, Day(2027, m, 15)),
    ]);
    Journal withdraw(Journal j, int amount) => j.adding(
          move(
            from: project.pocket,
            to: Pocket.unallocated,
            amount: amount,
            journal: j,
            on: Day(2027, 3, 20),
            newId: newId,
          ),
        );
    List<Movement> repay(Journal j, int amount) => repayProject(
          project: project,
          from: Pocket.unallocated,
          amount: amount,
          journal: j,
          on: Day(2027, 3, 21),
          newId: newId,
        );

    test('la date redevient celle d\'avant le retrait', () {
      var j = withdraw(saved, 60000);
      j = j.adding(repay(j, 60000));
      final f = forecastProject(project, j, Day(2027, 4, 1));
      expect((f.rate!.amount, f.rate!.days), (90000, 90));
      expect(f.arrival, Day(2027, 7, 30));
    });
    test('un remboursement ne relance pas un projet à l\'arrêt', () {
      var j = withdraw(saved, 60000);
      j = j.adding(repay(j, 60000));
      expect(
        forecastProject(project, j, Day(2027, 4, 19)).status,
        ForecastStatus.stalled,
      );
    });
    test('limité à ce qui a été retiré', () {
      expect(repayable(project, saved), 0);
      var j = withdraw(saved, 60000);
      expect(repayable(project, j), 60000);
      expect(() => repay(j, 60001), throwsArgumentError);
      j = j.adding(repay(j, 25000));
      expect(repayable(project, j), 35000);
    });
  });

  test('un mouvement ne peut pas alimenter une date passée', () {
    expect(
      () => Movement(
        id: 'x',
        kind: MovementKind.transfer,
        date: Day(2027, 4, 2),
        fundsFrom: Day(2027, 4, 1),
        amount: 1,
        from: Pocket.unallocated,
        to: taxi.pocket,
      ),
      throwsArgumentError,
    );
  });

  group('dépassement et couverture', () {
    final fun = env(
      'fun',
      funding: PercentFunding(50),
      leftover: Leftover.toUnallocated,
    );
    final early = Day(2027, 4, 29);
    Journal topUp(Journal j, Envelope e, int amount, Day on) => j.adding(
          move(
            from: Pocket.unallocated,
            to: e.pocket,
            amount: amount,
            journal: j,
            on: on,
            newId: newId,
          ),
        );
    final funded = earn(
      earn(empty, 10000, Day(2027, 4, 1), envelopes: [fun]),
      60000,
      early,
      envelopes: [fun],
      forNextMonth: true,
    );

    test('dépenser l\'argent de mai en avril reste visible', () {
      final j = buyFrom(funded, fun, 12000, early);
      expect(available(fun, j, early), -7000);
      expect(close(j, fun, Day(2027, 3, 31), Day(2027, 5, 1)), isEmpty);
      final covered = topUp(j, fun, 7000, early);
      expect(available(fun, covered, early), 0);
      expect(available(fun, covered, Day(2027, 5, 1)), 30000);
    });
    test('rendre l\'argent de mai n\'est pas un dépassement', () {
      final j = funded.adding(
        move(
          from: fun.pocket,
          to: Pocket.unallocated,
          amount: 30000,
          journal: funded,
          on: early,
          newId: newId,
        ),
      );
      expect(available(fun, j, early), 0);
      expect(available(fun, j, Day(2027, 5, 1)), 5000);
    });
    test('hebdomadaire : dépense avant le premier lundi du mois', () {
      final may = earn(empty, 100000, Day(2027, 5, 1), envelopes: [taxi]);
      final j = buyFrom(may, taxi, 2000, Day(2027, 5, 1));
      expect(available(taxi, j, Day(2027, 5, 1)), -2000);
    });
    test('hebdomadaire : couvrir le montant affiché suffit', () {
      final april = earn(empty, 100000, Day(2027, 4, 1), envelopes: [taxi]);
      final monday = Day(2027, 4, 5);
      var j = buyFrom(april, taxi, 13000, monday);
      expect(available(taxi, j, monday), -3000);
      j = topUp(j, taxi, 3000, monday);
      expect(available(taxi, j, monday), 0);
      expect(available(taxi, j, Day(2027, 4, 12)), 10000);
    });
    test('hebdomadaire : un ajout ne remplace pas le versement du mois', () {
      final saturday = Day(2027, 5, 1);
      final opened = Journal(
        openBudget(available: 5000, on: saturday, newId: newId),
      );
      final j = topUp(opened, taxi, 2000, saturday);
      expect(available(taxi, j, saturday), 2000);
      expect(propose(j, 100000, saturday, envelopes: [taxi]).amounts, {
        taxi.pocket: 50000,
      });
    });
    test('achat : le solde restant ignore l\'argent du mois suivant', () {
      final a = checkAffordability(
        price: 1000,
        envelope: fun,
        journal: funded,
        today: early,
        startDay: 1,
      );
      expect(a.envelopeAfter, 4000);
    });
  });

  test('un remboursement ne remplace pas la cotisation fixe', () {
    final project = Project(
      id: 'moto',
      name: 'Moto',
      target: 500000,
      plannedMonthly: 30000,
      createdOn: Day(2027, 1, 1),
      funding: FixedFunding(30000),
    );
    final april = Day(2027, 4, 1);
    int proposed(Journal j) =>
        proposeAllocation(
          income: 100000,
          journal: j,
          envelopes: [],
          reserves: [],
          projects: [project],
          today: april,
          startDay: 1,
        ).amounts[project.pocket] ??
        0;
    Movement take(Day on) => Movement(
          id: newId(),
          kind: MovementKind.transfer,
          date: on,
          amount: 10000,
          from: project.pocket,
          to: Pocket.unallocated,
        );
    final saved = Journal([
      Movement(
        id: newId(),
        kind: MovementKind.opening,
        date: Day(2027, 1, 1),
        amount: 50000,
        to: project.pocket,
      ),
    ]);
    final withdrawn = saved.adding([take(Day(2027, 3, 20))]);
    final repaid = withdrawn.adding(
      repayProject(
        project: project,
        from: Pocket.unallocated,
        amount: 10000,
        journal: withdrawn,
        on: april,
        newId: newId,
      ),
    );
    expect(proposed(repaid), 30000);
    expect(proposed(saved.adding([take(april)])), 30000);
  });

  test('erreurs sans montant', () {
    final j = Journal(
        openBudget(available: 98765, on: Day(2027, 4, 1), newId: newId));
    expect(
      () => move(
        from: Pocket.unallocated,
        to: taxi.pocket,
        amount: 123456,
        journal: j,
        on: Day(2027, 4, 1),
        newId: newId,
      ),
      throwsA(
        isA<ArgumentError>().having(
          (e) => '$e',
          'message',
          allOf(isNot(contains('98765')), isNot(contains('123456'))),
        ),
      ),
    );
  });

  test('l\'argent de mai retiré en avril est redemandé en mai', () {
    for (final (e, held) in [
      (env('rent', funding: FixedFunding(40000)), 40000),
      (taxi, 50000),
    ]) {
      final paid = earn(empty, 100000, Day(2027, 4, 29),
          envelopes: [e], forNextMonth: true);
      expect(paid.balance(e.pocket), held);
      final j = paid.adding(move(
          from: e.pocket,
          to: Pocket.unallocated,
          amount: held,
          journal: paid,
          on: Day(2027, 4, 30),
          newId: newId));
      expect(propose(j, 100000, Day(2027, 5, 1), envelopes: [e]).amounts,
          {e.pocket: held});
      expect(propose(paid, 100000, Day(2027, 5, 1), envelopes: [e]).amounts,
          isEmpty);
    }
  });
}
