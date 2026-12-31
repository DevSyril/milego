import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

final created = Day(2027, 4, 1);
final today = Day(2027, 4, 11);
const pocket = Pocket.project('moto');

void main() {
  Project project(Day? deadline,
          {List<Suspension> stops = const [], int planned = 30000}) =>
      Project(
          id: 'moto',
          name: 'Moto',
          target: 100000,
          plannedMonthly: planned,
          createdOn: created,
          suspensions: stops,
          deadline: deadline);
  Journal held(int amount) => Journal([
        Movement(
            id: 'a',
            kind: MovementKind.transfer,
            date: created,
            amount: amount,
            from: Pocket.unallocated,
            to: pocket)
      ]);

  test('jours restants, jusqu\'après l\'échéance', () {
    int? left(Day? d) => project(d).daysLeftOn(today);
    expect(left(null), isNull);
    expect(left(today.addDays(60)), 60);
    expect(left(today), 0);
    expect(left(today.addDays(-3)), -3);
  });

  test('la part du temps écoulée va de 0 à 1', () {
    double? elapsed(Day? d, Day on) => project(d).elapsedOn(on);
    expect(elapsed(null, today), isNull);
    final d = created.addDays(40);
    expect(elapsed(d, created), 0);
    expect(elapsed(d, today), .25);
    expect(elapsed(d, d.addDays(5)), 1);
    // An imported project may hold any date.
    expect(elapsed(created, created), 1);
    expect(elapsed(d, created.addDays(-5)), 0);
  });

  test('copyWith garde l\'échéance, ou la change', () {
    final p = project(today);
    expect(p.copyWith(name: 'x').deadline, today);
    expect(p.pause(today).resume(today).deadline, today);
    expect(p.copyWith(deadline: created).deadline, created);
  });

  group('ce qu\'il faut par mois', () {
    int? needed(Project p, {int saved = 40000}) =>
        monthlyToDeadline(p, held(saved), today);

    test('de quoi arriver le jour dit', () {
      final p = project(today.addDays(50));
      // 60 000 F in 50 days.
      expect(needed(p), 36000);
      final kept = p.copyWith(plannedMonthly: 36000);
      expect(forecastProject(kept, held(40000), today).arrival, p.deadline);
    });
    test('arrondi au franc supérieur', () {
      final p = project(today.addDays(70));
      expect(needed(p), 25715);
      for (final n in [25715, 25714]) {
        final arrival = forecastProject(
                p.copyWith(plannedMonthly: n), held(40000), today)
            .arrival!;
        expect(arrival <= p.deadline!, n == 25715);
      }
    });
    test('les jours suspendus ne comptent pas', () {
      final stop = Suspension(today.addDays(10), today.addDays(30));
      final p = project(today.addDays(80), stops: [stop]);
      expect(needed(p), 30000);
      expect(forecastProject(p, held(40000), today).arrival, p.deadline);
      // It ends during the stop: only the days before count.
      final during = project(today.addDays(20), stops: [
        Suspension(today.addDays(15), today.addDays(30)),
      ]);
      expect(needed(during), 60000);
    });
    test('à moins de 30 jours, tout ce qui reste', () {
      expect(needed(project(today.addDays(10))), 60000);
    });
    test('rien à proposer', () {
      expect(needed(project(null)), isNull);
      expect(needed(project(today)), isNull);
      expect(needed(project(today.addDays(-1))), isNull);
      expect(needed(project(today.addDays(50)), saved: 100000), isNull);
      expect(needed(project(today.addDays(50)).pause(today)), isNull);
      final stop = Suspension(today, today.addDays(60));
      expect(needed(project(today.addDays(50), stops: [stop])), isNull);
    });
  });
}
