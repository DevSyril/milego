import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

const fun = Pocket.envelope('fun');
const moto = Pocket.project('moto');

Movement closing(int amount, Day on, {Pocket to = Pocket.unallocated}) =>
    Movement(
        id: 'close:fun:$on',
        kind: MovementKind.closing,
        date: on,
        amount: amount,
        from: fun,
        to: to);

Movement expense(int amount, Day on) => Movement(
    id: 'late',
    kind: MovementKind.expense,
    date: on,
    amount: amount,
    from: fun);

void main() {
  final april30 = Day(2027, 4, 30);
  final may31 = Day(2027, 5, 31);

  Journal journal(List<Movement> closings, {int spentSince = 0}) => Journal([
        Movement(
            id: 'o',
            kind: MovementKind.opening,
            date: Day(2027, 4, 1),
            amount: closings.fold(0, (sum, m) => sum + m.amount),
            to: fun),
        ...closings,
        if (spentSince > 0)
          Movement(
              id: 's',
              kind: MovementKind.expense,
              date: Day(2027, 5, 1),
              amount: spentSince,
              from: Pocket.unallocated),
      ]);

  List<(int, int?)> amounts(Movement e, Journal j) => [
        for (final c in correctClosings(e, j))
          (c.before.amount, c.after?.amount)
      ];

  test('la clôture est réduite de la dépense', () {
    final j = journal([closing(5000, april30)]);
    expect(amounts(expense(3000, april30), j), [(5000, 2000)]);
    final [c] = correctClosings(expense(3000, april30), j);
    expect((c.after!.id, c.after!.date), (c.before.id, april30));
    expect(c.returned, 3000);
  });
  test('une clôture entièrement reprise disparaît, puis la suivante', () {
    final j = journal([closing(2000, april30), closing(4000, may31)]);
    expect(amounts(expense(3000, Day(2027, 4, 12)), j),
        [(2000, null), (4000, 3000)]);
  });
  test('jamais plus que ce que la destination contient encore', () {
    expect(
        amounts(expense(3000, april30),
            journal([closing(5000, april30)], spentSince: 4000)),
        [(5000, 4000)]);
    expect(
        amounts(expense(3000, april30),
            journal([closing(5000, april30)], spentSince: 5000)),
        isEmpty);
  });
  test('deux destinations', () {
    final j = journal([closing(2000, april30, to: moto), closing(4000, may31)]);
    expect(amounts(expense(3000, april30), j), [(2000, null), (4000, 3000)]);
  });
  test('période en cours, ou autre enveloppe : rien à corriger', () {
    final j = journal([closing(5000, april30)]);
    expect(correctClosings(expense(3000, Day(2027, 5, 1)), j), isEmpty);
    final other = Movement(
        id: 'x',
        kind: MovementKind.expense,
        date: april30,
        amount: 100,
        from: const Pocket.envelope('food'));
    expect(correctClosings(other, j), isEmpty);
  });
}
