import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

final today = Day(2027, 1, 10);

Envelope env(String id, Funding funding,
        {int position = 0, bool essential = false}) =>
    Envelope(
        id: id,
        name: id,
        position: position,
        createdOn: Day(2027, 1, 1),
        essential: essential,
        funding: funding);

Reserve reserve(String id, int target, Day due) =>
    Reserve(id: id, name: id, target: target, due: due);

Project project({ProjectStatus status = ProjectStatus.active}) => Project(
    id: 'moto',
    name: 'Moto',
    target: 500000,
    plannedMonthly: 30000,
    createdOn: Day(2027, 1, 1),
    status: status,
    funding: PercentFunding(20));

AllocationProposal propose(int income,
        {Journal? journal,
        List<Envelope> envelopes = const [],
        List<Reserve> reserves = const [],
        Project? project}) =>
    proposeAllocation(
        income: income,
        journal: journal ?? Journal([]),
        envelopes: envelopes,
        reserves: reserves,
        project: project,
        today: today,
        startDay: 1);

final rent = env('rent', FixedFunding(40000), position: 1, essential: true);

void main() {
  test('exemple du PRD', () {
    final p = propose(150000,
        envelopes: [env('food', PercentFunding(50)), rent],
        reserves: [reserve('r', 90000, Day(2027, 6, 15))],
        project: project());
    expect(p.amounts, {
      Pocket.reserve('r'): 15000,
      Pocket.envelope('rent'): 40000,
      Pocket.envelope('food'): 47500,
      Pocket.project('moto'): 19000,
    });
    expect(p.unallocatedAfter, 28500);
  });
  test('échéance la plus proche d\'abord', () {
    final p = propose(20000, reserves: [
      reserve('a', 45000, Day(2027, 3, 15)),
      reserve('b', 30000, Day(2027, 2, 15)),
    ]);
    expect(p.amounts, {Pocket.reserve('b'): 15000, Pocket.reserve('a'): 5000});
    expect(p.unallocatedAfter, 0);
  });
  test('montants fixes : essentielles d\'abord', () {
    final p =
        propose(50000, envelopes: [env('fun', FixedFunding(20000)), rent]);
    expect(p.amounts,
        {Pocket.envelope('rent'): 40000, Pocket.envelope('fun'): 10000});
  });
  test('parts arrondies au franc inférieur', () {
    final p = propose(1001, envelopes: [
      env('a', PercentFunding(33)),
      env('b', PercentFunding(33), position: 1),
    ]);
    expect(p.amounts, {Pocket.envelope('a'): 330, Pocket.envelope('b'): 330});
    expect(p.unallocatedAfter, 341);
  });
  test('À répartir négatif comblé en premier', () {
    final debt = Journal([
      Movement(
          id: 'a',
          kind: MovementKind.adjustment,
          date: today,
          amount: 3000,
          from: Pocket.unallocated),
    ]);
    final half = [env('a', PercentFunding(50))];
    final p = propose(10000, journal: debt, envelopes: half);
    expect(p.amounts, {Pocket.envelope('a'): 3500});
    expect(p.unallocatedAfter, 3500);
    final tooSmall = propose(1000, journal: debt, envelopes: half);
    expect(tooSmall.amounts, isEmpty);
    expect(tooSmall.unallocatedAfter, -2000);
  });
  test('À répartir positif : seul le revenu est réparti', () {
    final savings = Journal([
      Movement(
          id: 'o',
          kind: MovementKind.opening,
          date: today,
          amount: 5000,
          to: Pocket.unallocated),
    ]);
    final p = propose(1000,
        journal: savings, envelopes: [env('a', PercentFunding(50))]);
    expect(p.amounts, {Pocket.envelope('a'): 500});
    expect(p.unallocatedAfter, 5500);
  });
  test('second revenu du mois : montant fixe déjà versé', () {
    final paid = Journal([
      Movement(
          id: 'i',
          kind: MovementKind.income,
          date: today,
          amount: 40000,
          to: Pocket.unallocated),
      Movement(
          id: 't',
          kind: MovementKind.transfer,
          date: today,
          amount: 40000,
          from: Pocket.unallocated,
          to: rent.pocket),
    ]);
    final p = propose(30000, journal: paid, envelopes: [rent]);
    expect(p.amounts, isEmpty);
    expect(p.unallocatedAfter, 30000);
  });
  test('pourcentages au-delà de 100 % refusés, projet compris', () {
    expect(
        () => propose(1000, envelopes: [
              env('a', PercentFunding(60)),
              env('b', PercentFunding(41)),
            ]),
        throwsArgumentError);
    expect(
        () => propose(1000,
            envelopes: [env('a', PercentFunding(81))], project: project()),
        throwsArgumentError);
  });
  test('projet en pause ignoré', () {
    final p = propose(1000, project: project(status: ProjectStatus.paused));
    expect(p.amounts, isEmpty);
  });
  test('revenu nul ou négatif refusé', () {
    expect(() => propose(0), throwsArgumentError);
  });
}
