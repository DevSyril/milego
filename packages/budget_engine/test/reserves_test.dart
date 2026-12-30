import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

Reserve reserve({int target = 90000, Day? due}) => Reserve(
    id: 'r', name: 'Loyer', target: target, due: due ?? Day(2027, 6, 15));

final r = reserve();

Movement opening(Day on) => Movement(
    id: 'open',
    kind: MovementKind.opening,
    date: on,
    amount: 200000,
    to: Pocket.unallocated);

Movement transfer(String id, int amount, Day on, {Pocket? from}) => Movement(
    id: id,
    kind: MovementKind.transfer,
    date: on,
    amount: amount,
    from: from ?? Pocket.unallocated,
    to: r.pocket);

void main() {
  test('90 000 F sur 6 mois donnent 15 000 F', () {
    expect(reserveMonthlyShare(r, Journal([]), Day(2027, 1, 10), 1), 15000);
    expect(reserveDue(r, Journal([]), Day(2027, 1, 10), 1), 15000);
  });
  test('part déjà versée : rien de plus ce mois-ci', () {
    final day = Day(2027, 1, 10);
    final j = Journal([opening(day), transfer('t', 15000, day)]);
    expect(reserveMonthlyShare(r, j, Day(2027, 1, 20), 1), 15000);
    expect(reserveDue(r, j, Day(2027, 1, 20), 1), 0);
  });
  test('versement partiel, y compris depuis une enveloppe', () {
    final day = Day(2027, 1, 10);
    final j = Journal([
      opening(day),
      transfer('t', 4000, day),
      transfer('u', 1000, day, from: Pocket.envelope('fun')),
    ]);
    expect(reserveDue(r, j, Day(2027, 1, 20), 1), 10000);
  });
  test('part manquée redistribuée', () {
    expect(reserveMonthlyShare(r, Journal([]), Day(2027, 2, 10), 1), 18000);
  });
  test('arrondi au franc supérieur', () {
    expect(
        reserveMonthlyShare(
            reserve(target: 100000), Journal([]), Day(2027, 1, 10), 1),
        16667);
  });
  test('réserve pleine, puis payée et reconduite', () {
    final j = Journal([
      opening(Day(2027, 1, 10)),
      transfer('t', 90000, Day(2027, 1, 10)),
      Movement(
          id: 'pay',
          kind: MovementKind.expense,
          date: Day(2027, 6, 15),
          amount: 90000,
          from: r.pocket),
    ]);
    expect(reserveDue(r, j, Day(2027, 6, 10), 1), 0);
    final renewed = reserve(due: Day(2028, 6, 15));
    expect(reserveDue(renewed, j, Day(2027, 6, 16), 1), 0);
    expect(reserveMonthlyShare(renewed, j, Day(2027, 7, 1), 1), 7500);
  });

  for (final to in [Pocket.unallocated, const Pocket.envelope('food')]) {
    test('argent repris dans la réserve vers $to : redemandé', () {
      final j = Journal([
        opening(Day(2027, 1, 10)),
        for (var m = 1; m <= 6; m++) transfer('t$m', 15000, Day(2027, m, 2)),
        Movement(
            id: 'w',
            kind: MovementKind.transfer,
            date: Day(2027, 6, 5),
            amount: 20000,
            from: r.pocket,
            to: to),
      ]);
      expect(reserveDue(r, j, Day(2027, 6, 24), 1), 20000);
    });
  }
}
