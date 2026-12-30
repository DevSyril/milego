import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

final today = Day(2027, 4, 1);

final project = Project(
    id: 'moto',
    name: 'Moto',
    target: 210000,
    plannedMonthly: 30000,
    createdOn: Day(2027, 1, 1));

Envelope env({EnvelopeType type = EnvelopeType.daily}) => Envelope(
    id: 'fun',
    name: 'Loisirs',
    position: 0,
    createdOn: Day(2027, 1, 1),
    type: type);

Movement put(String id, Pocket p, int amount, Day on) => Movement(
    id: id,
    kind: MovementKind.adjustment,
    date: on,
    amount: amount.abs(),
    from: amount < 0 ? p : null,
    to: amount < 0 ? null : p);

/// The project holds 90 000 F and saves 1 000 F a day.
Journal journal(
        {required int envelope, required int unallocated, int reserve = 0}) =>
    Journal([
      for (var m = 1; m <= 3; m++)
        put('p$m', project.pocket, 30000, Day(2027, m, 15)),
      if (envelope != 0) put('e', env().pocket, envelope, today),
      if (unallocated != 0) put('u', Pocket.unallocated, unallocated, today),
      if (reserve != 0) put('r', Pocket.reserve('r'), reserve, today),
    ]);

Affordability check(int price, Journal j,
        {bool withProject = true,
        EnvelopeType type = EnvelopeType.daily,
        Day? on}) =>
    checkAffordability(
        price: price,
        envelope: env(type: type),
        journal: j,
        project: withProject ? project : null,
        today: on ?? today,
        startDay: 1);

void main() {
  test('l\'enveloppe suffit', () {
    final a = check(5000, journal(envelope: 29000, unallocated: 0));
    expect(a.verdict, Verdict.yes);
    expect(a.fromEnvelope, 5000);
    expect(a.envelopeAfter, 24000);
    expect(a.paceAfter, 800);
    expect(a.projectDelayDays, isNull);
  });
  test('paiement unique : pas de rythme par jour', () {
    final a = check(5000, journal(envelope: 29000, unallocated: 0),
        type: EnvelopeType.singlePayment);
    expect(a.paceAfter, isNull);
    expect(a.envelopeAfter, 24000);
  });
  test('À répartir complète', () {
    final a = check(8000, journal(envelope: 5000, unallocated: 3000));
    expect(a.verdict, Verdict.yesWithTradeoff);
    expect((a.fromEnvelope, a.fromUnallocated, a.fromProject), (5000, 3000, 0));
    expect(a.envelopeAfter, 0);
  });
  test('le projet complète et recule de 12 jours', () {
    final a = check(20000, journal(envelope: 5000, unallocated: 3000));
    expect(a.verdict, Verdict.delaysProject);
    expect((a.fromEnvelope, a.fromUnallocated, a.fromProject),
        (5000, 3000, 12000));
    expect(a.projectDelayDays, 12);
    expect(a.missing, 0);
  });
  test('projet à l\'arrêt : montant sans estimation de jours', () {
    final a = check(20000, journal(envelope: 5000, unallocated: 3000),
        on: Day(2027, 4, 30));
    expect(a.verdict, Verdict.delaysProject);
    expect(a.fromProject, 12000);
    expect(a.projectDelayDays, isNull);
  });
  test('argent insuffisant', () {
    final a = check(100000, journal(envelope: 5000, unallocated: 3000));
    expect(a.verdict, Verdict.notNow);
    expect(a.missing, 2000);
  });
  test('les réserves ne comptent jamais', () {
    final a = check(
        100000, journal(envelope: 5000, unallocated: 3000, reserve: 50000));
    expect(a.verdict, Verdict.notNow);
    expect(a.missing, 2000);
  });
  test('enveloppe déjà négative : elle compte pour zéro', () {
    final a = check(4000, journal(envelope: -2000, unallocated: 5000));
    expect(a.verdict, Verdict.yesWithTradeoff);
    expect((a.fromEnvelope, a.fromUnallocated), (0, 4000));
    expect(a.envelopeAfter, -2000);
  });
  test('À répartir négatif : il compte pour zéro', () {
    final a = check(4000, journal(envelope: 1000, unallocated: -500));
    expect(a.verdict, Verdict.delaysProject);
    expect((a.fromUnallocated, a.fromProject), (0, 3000));
  });
  test('sans projet', () {
    final a = check(9000, journal(envelope: 5000, unallocated: 3000),
        withProject: false);
    expect(a.verdict, Verdict.notNow);
    expect(a.missing, 1000);
  });
  test('prix nul refusé', () {
    expect(() => check(0, journal(envelope: 5000, unallocated: 0)),
        throwsArgumentError);
  });
}
