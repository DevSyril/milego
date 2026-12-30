import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

Envelope env(
        {bool essential = false,
        EnvelopeType type = EnvelopeType.daily,
        Day? createdOn}) =>
    Envelope(
        id: 'fun',
        name: 'Loisirs',
        position: 0,
        createdOn: createdOn ?? Day(2027, 1, 1),
        essential: essential,
        type: type);

final fun = env();

Movement expense(int amount, Day on) => Movement(
    id: 'e$on',
    kind: MovementKind.expense,
    date: on,
    amount: amount,
    from: fun.pocket);

Journal journal({int funding = 100000}) => Journal([
      Movement(
          id: 'o',
          kind: MovementKind.opening,
          date: Day(2027, 1, 1),
          amount: funding,
          to: fun.pocket),
      expense(10000, Day(2027, 3, 8)),
      expense(8000, Day(2027, 3, 17)),
      expense(12000, Day(2027, 3, 28)),
      expense(10000, Day(2027, 4, 4)),
    ]);

final monday = Day(2027, 4, 5);
final sunday = Day(2027, 4, 11);

void main() {
  test('accepté un lundi : commence le jour même', () {
    final c = proposeChallenge(fun, journal(), monday)!;
    expect(c.envelopeId, 'fun');
    expect((c.reference, c.target), (10000, 8000));
    expect(c.week, Period(monday, Day(2027, 4, 11)));
  });
  test('accepté un mercredi : commence le lundi suivant', () {
    final j = journal().adding([expense(9999, Day(2027, 4, 6))]);
    final c = proposeChallenge(fun, j, Day(2027, 4, 7))!;
    expect(c.reference, 10000);
    expect(c.week, Period(Day(2027, 4, 12), Day(2027, 4, 18)));
  });
  test('économie = référence moins dépense, jamais négative', () {
    final c = proposeChallenge(fun, journal(), monday)!;
    Journal spending(int amount) =>
        journal().adding([expense(amount, Day(2027, 4, 6))]);
    expect(challengeSavings(c, spending(7000)), 3000);
    expect(challengeSavings(c, spending(12000)), 0);
  });
  test('versement limité au solde de l\'enveloppe', () {
    final j = journal(funding: 48000).adding([expense(7000, Day(2027, 4, 6))]);
    final c = proposeChallenge(fun, j, monday)!;
    expect(challengeSavings(c, j), 3000);
    expect(challengeTransferable(c, fun, j, sunday.addDays(1), 1), 1000);
    final overdrawn =
        journal(funding: 46000).adding([expense(7000, Day(2027, 4, 6))]);
    expect(challengeTransferable(c, fun, overdrawn, sunday.addDays(1), 1), 0);
  });
  test('économie déjà sortie à la clôture : rien de plus à verser', () {
    final c = proposeChallenge(fun, journal(), monday)!;
    Movement closing(int amount) => Movement(
        id: 'close',
        kind: MovementKind.closing,
        date: sunday,
        amount: amount,
        from: fun.pocket,
        to: Pocket.unallocated);
    final before = journal();
    final savings = challengeSavings(c, before);
    expect(savings, greaterThan(400));
    int left(int swept) => challengeTransferable(
        c, fun, before.adding([closing(swept)]), sunday.addDays(1), 1);
    expect(left(savings), 0);
    expect(left(savings - 400), 400);
    expect(challengeSwept(c, before.adding([closing(savings)])), savings);
  });
  test('jamais l\'argent reçu pour le mois suivant', () {
    final j = journal(funding: 47000).adding([
      expense(7000, Day(2027, 4, 6)),
      Movement(
          id: 'early',
          kind: MovementKind.allocation,
          date: Day(2027, 4, 28),
          fundsFrom: Day(2027, 5, 1),
          amount: 20000,
          from: Pocket.unallocated,
          to: fun.pocket),
    ]);
    final c = proposeChallenge(fun, j, monday)!;
    expect(challengeTransferable(c, fun, j, Day(2027, 4, 29), 1), 0);
  });
  test('moins de 4 semaines complètes : aucun défi', () {
    expect(
        proposeChallenge(env(createdOn: Day(2027, 3, 10)), journal(), monday),
        isNull);
    expect(proposeChallenge(env(createdOn: Day(2027, 3, 8)), journal(), monday),
        isNotNull);
  });
  test('essentielle, paiement unique ou sans dépense : aucun défi', () {
    expect(proposeChallenge(env(essential: true), journal(), monday), isNull);
    expect(
        proposeChallenge(
            env(type: EnvelopeType.singlePayment), journal(), monday),
        isNull);
    expect(proposeChallenge(fun, Journal([]), monday), isNull);
  });
}
