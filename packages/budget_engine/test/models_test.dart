import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

Envelope env(
        {EnvelopeType type = EnvelopeType.daily,
        EnvelopePeriod period = EnvelopePeriod.month}) =>
    Envelope(
        id: 'food',
        name: 'Alimentation',
        position: 0,
        createdOn: Day(2027, 1, 1),
        type: type,
        period: period);

Project project({int target = 1000, List<Milestone> milestones = const []}) =>
    Project(
        id: 'p',
        name: 'Moto',
        target: target,
        plannedMonthly: 0,
        createdOn: Day(2027, 1, 1),
        milestones: milestones);

void main() {
  test('12 000 F pour 9 jours donnent 1 300 F par jour', () {
    expect(dailyPace(env(), 12000, Day(2027, 4, 22), 1), 1300);
  });
  test('rythme sur les jours restants de la semaine', () {
    final weekly = env(period: EnvelopePeriod.week);
    expect(dailyPace(weekly, 4000, Day(2027, 4, 8), 1), 1000);
  });
  test('solde négatif et paiement unique', () {
    expect(dailyPace(env(), -500, Day(2027, 4, 22), 1), 0);
    expect(
        dailyPace(
            env(type: EnvelopeType.singlePayment), 12000, Day(2027, 4, 22), 1),
        isNull);
  });
  test('réserve reconduite', () {
    Reserve reserve(Repeat repeat) => Reserve(
        id: 'r',
        name: 'Assurance',
        target: 30000,
        due: Day(2027, 1, 31),
        repeat: repeat);
    final next = reserve(Repeat.quarterly).next()!;
    expect(next.due, Day(2027, 4, 30));
    expect(next.pocket, Pocket.reserve('r'));
    expect(next.target, 30000);
    expect(next.repeat, Repeat.quarterly);
    expect(reserve(Repeat.yearly).next()!.due, Day(2028, 1, 31));
    expect(reserve(Repeat.none).next(), isNull);
  });
  test('valeurs invalides refusées', () {
    expect(() => PercentFunding(101), throwsArgumentError);
    expect(() => PercentFunding(0), throwsArgumentError);
    expect(() => FixedFunding(-1), throwsArgumentError);
    expect(() => project(target: 0), throwsArgumentError);
  });
  test('cinq paliers au plus', () {
    List<Milestone> steps(int n) =>
        [for (var i = 1; i <= n; i++) Milestone('Palier $i', i * 100)];
    expect(project(milestones: steps(5)).milestones, hasLength(5));
    expect(() => project(milestones: steps(6)), throwsArgumentError);
  });
}
