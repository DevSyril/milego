import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

final created = Day(2027, 1, 1);

Project project(
        {int target = 210000,
        int planned = 30000,
        ProjectStatus status = ProjectStatus.active}) =>
    Project(
        id: 'moto',
        name: 'Moto',
        target: target,
        plannedMonthly: planned,
        createdOn: created,
        status: status);

Movement contribution(int amount, Day on) => Movement(
    id: 'c$on',
    kind: MovementKind.transfer,
    date: on,
    amount: amount,
    from: Pocket.unallocated,
    to: Pocket.project('moto'));

Movement withdrawal(int amount, {required Day on}) => Movement(
    id: 'w$on',
    kind: MovementKind.transfer,
    date: on,
    amount: amount,
    from: Pocket.project('moto'),
    to: Pocket.unallocated);

final j = Journal([
  contribution(30000, Day(2027, 1, 15)),
  contribution(30000, Day(2027, 2, 15)),
  contribution(30000, Day(2027, 3, 15)),
]);
final empty = Journal([]);

void expectRate(ProjectForecast f, int amount, int days) {
  expect((f.rate!.amount, f.rate!.days), (amount, days));
}

void main() {
  test('exemple du PRD : 120 jours, puis 132 après un retrait', () {
    final f = forecastProject(project(), j, Day(2027, 4, 1));
    expect(f.status, ForecastStatus.onTrack);
    expect(f.remaining, 120000);
    expect(f.arrival, Day(2027, 7, 30));
    expect(f.daysLost(12000), 12);
    final after = j.adding([withdrawal(12000, on: Day(2027, 4, 1))]);
    expect(forecastProject(project(), after, Day(2027, 4, 1)).arrival,
        Day(2027, 8, 11));
  });
  test('jours gagnés, limités au montant restant', () {
    final f = forecastProject(project(), j, Day(2027, 4, 1));
    expect(f.daysGained(3000), 3);
    expect(f.daysGained(500000), 120);
  });
  test('arrivée arrondie au jour supérieur', () {
    final f = forecastProject(project(target: 210001), j, Day(2027, 4, 1));
    expect(f.arrival, Day(2027, 7, 31));
  });
  test('moins de 30 jours : cotisation prévue', () {
    final f = forecastProject(project(), empty, Day(2027, 1, 10));
    expectRate(f, 30000, 30);
    expect(f.arrival, Day(2027, 1, 10).addDays(210));
  });
  test('30 à 34 jours sans versement : cotisation prévue conservée', () {
    final f = forecastProject(project(), empty, Day(2027, 2, 4));
    expect(f.status, ForecastStatus.onTrack);
    expectRate(f, 30000, 30);
  });
  test('35 jours sans versement : à l\'arrêt', () {
    final f = forecastProject(project(), empty, Day(2027, 2, 5));
    expect(f.status, ForecastStatus.stalled);
    expect(f.arrival, isNull);
    expect(f.rate, isNull);
    expect(f.daysLost(1000), isNull);
    expect(f.daysGained(1000), isNull);
  });
  test('à l\'arrêt 35 jours après le dernier versement', () {
    final last = Day(2027, 3, 15);
    expect(forecastProject(project(), j, last.addDays(34)).status,
        ForecastStatus.onTrack);
    expect(forecastProject(project(), j, last.addDays(35)).status,
        ForecastStatus.stalled);
  });
  test('rythme stable en fin de mois', () {
    final monthly = Journal([
      for (var m = 2; m <= 10; m++) contribution(30000, Day(2027, m, 1)),
    ]);
    final p = project(target: 1000000);
    expectRate(forecastProject(p, monthly, Day(2027, 9, 30)), 90000, 92);
    expectRate(forecastProject(p, monthly, Day(2027, 10, 1)), 90000, 92);
  });
  test('montant de départ : compté dans le solde, pas dans le rythme', () {
    final start = Journal([contribution(50000, created)]);
    final early = forecastProject(project(), start, Day(2027, 1, 10));
    expect(early.remaining, 160000);
    expectRate(early, 30000, 30);
    final later = start.adding([contribution(31000, Day(2027, 3, 20))]);
    expectRate(forecastProject(project(), later, Day(2027, 4, 1)), 31000, 90);
  });
  test('cotisation prévue nulle : à l\'arrêt', () {
    expect(forecastProject(project(planned: 0), empty, Day(2027, 1, 10)).status,
        ForecastStatus.stalled);
  });
  test('objectif atteint, même longtemps après', () {
    final full = Journal([contribution(210000, Day(2027, 1, 15))]);
    for (final day in [Day(2027, 1, 20), Day(2027, 6, 1)]) {
      final f = forecastProject(project(), full, day);
      expect(f.status, ForecastStatus.reached);
      expect(f.remaining, 0);
      expect(f.arrival, day);
    }
  });
  test('projet en pause', () {
    final f = forecastProject(
        project(status: ProjectStatus.paused), j, Day(2027, 4, 1));
    expect(f.status, ForecastStatus.inactive);
    expect(f.arrival, isNull);
  });

  test('objectif dépassé : un retrait couvert par le surplus ne retarde rien',
      () {
    final f = forecastProject(project(target: 70000), j, Day(2027, 4, 1));
    expect(f.status, ForecastStatus.reached);
    expect(f.daysLost(12000), 0);
    expect(f.daysLost(25000), 5);
  });

  test('date stable pendant les trois premiers mois', () {
    final monthly = Journal([
      for (var m = 1; m <= 4; m++) contribution(30000, Day(2027, m, 1)),
    ]);
    final p = project(target: 500000);
    Day arrival(Day today) => forecastProject(p, monthly, today).arrival!;
    expect(arrival(Day(2027, 2, 1)), Day(2028, 4, 16));
    expect(arrival(Day(2027, 2, 28)), Day(2028, 5, 13));
    expect(arrival(Day(2027, 3, 1)), Day(2028, 4, 14));
    expect(arrival(Day(2027, 3, 31)), Day(2028, 5, 14));
    expect(arrival(Day(2027, 4, 1)), Day(2028, 4, 15));
  });
  test('rythme réel dès que trois mois calendaires sont passés', () {
    expectRate(forecastProject(project(), j, Day(2027, 3, 31)), 30000, 30);
    final more = j.adding([contribution(9000, Day(2027, 3, 20))]);
    expectRate(forecastProject(project(), more, Day(2027, 4, 1)), 99000, 90);
  });
  test('sans cotisation prévue : rythme réel après 30 jours', () {
    final p = project(planned: 0);
    expect(
        forecastProject(p, j, Day(2027, 1, 30)).status, ForecastStatus.stalled);
    expectRate(forecastProject(p, j, Day(2027, 1, 31)), 30000, 30);
  });
}
