import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

final food = Pocket.envelope('food');
final fun = Pocket.envelope('fun');
final april = Period(Day(2027, 4, 1), Day(2027, 4, 30));

Movement mv(String id, MovementKind k, int amount,
        {Pocket? from, Pocket? to, Day? on}) =>
    Movement(
        id: id,
        kind: k,
        date: on ?? Day(2027, 4, 1),
        amount: amount,
        from: from,
        to: to);

final journal = Journal([
  mv('o', MovementKind.opening, 50000, to: Pocket.unallocated),
  mv('t', MovementKind.transfer, 30000, from: Pocket.unallocated, to: food),
  mv('e', MovementKind.expense, 4000, from: food, on: Day(2027, 4, 5)),
]);

void main() {
  test('soldes dérivés', () {
    expect(journal.total, 46000);
    expect(journal.balance(Pocket.unallocated), 20000);
    expect(journal.balance(food), 26000);
    expect(journal.balance(food, asOf: Day(2027, 4, 4)), 30000);
    expect(journal.balance(food, asOf: Day(2027, 4, 5)), 26000);
  });
  test('modifier ou supprimer une ancienne dépense recalcule tout', () {
    final edited = journal.replacing(
        mv('e', MovementKind.expense, 1000, from: food, on: Day(2027, 4, 5)));
    expect(edited.balance(food), 29000);
    expect(edited.total, 49000);
    expect(journal.removing('e').balance(food), 30000);
    expect(journal.balance(food), 26000);
  });
  test('modifier ou supprimer un mouvement inconnu est refusé', () {
    expect(
        () => journal.replacing(mv('x', MovementKind.expense, 1, from: food)),
        throwsArgumentError);
    expect(() => journal.removing('x'), throwsArgumentError);
  });
  test('un ajustement n\'est pas une dépense', () {
    final j =
        journal.adding([mv('a', MovementKind.adjustment, 500, from: food)]);
    expect(j.spent(food, april), 4000);
    expect(j.expenseCount(food, april), 1);
  });
  test('dépenses hors période ignorées', () {
    final j = journal.adding([
      mv('m', MovementKind.expense, 700, from: food, on: Day(2027, 5, 1)),
    ]);
    expect(j.spent(food, april), 4000);
    expect(j.expenseCount(food, april), 1);
  });
  test('versements reçus', () {
    final j = journal.adding([
      mv('c', MovementKind.transfer, 2000, from: fun, to: food),
      mv('r', MovementKind.transfer, 5000, from: food, to: Pocket.unallocated),
    ]);
    expect(j.funded(food, april), 25000);
    expect(j.funded(food, april, anySource: true), 27000);
  });
  test('mouvements invalides refusés', () {
    expect(() => mv('x', MovementKind.expense, 0, from: food),
        throwsArgumentError);
    expect(() => mv('x', MovementKind.expense, 5), throwsArgumentError);
    expect(() => mv('x', MovementKind.transfer, 1, from: food, to: food),
        throwsArgumentError);
    expect(() => journal.adding([mv('e', MovementKind.expense, 1, from: food)]),
        throwsArgumentError);
  });
  test('liste des mouvements non modifiable', () {
    expect(() => journal.movements.clear(), throwsUnsupportedError);
  });

  test('type et poches incompatibles refusés', () {
    expect(() => mv('x', MovementKind.expense, 1, from: food, to: fun),
        throwsArgumentError);
    expect(
        () => mv('x', MovementKind.income, 1, from: food), throwsArgumentError);
    expect(() => mv('x', MovementKind.opening, 1, from: food, to: fun),
        throwsArgumentError);
    expect(
        () => mv('x', MovementKind.transfer, 1, to: food), throwsArgumentError);
    expect(() => mv('x', MovementKind.closing, 1, from: food),
        throwsArgumentError);
    expect(() => mv('x', MovementKind.adjustment, 1, from: food, to: fun),
        throwsArgumentError);
  });
}
