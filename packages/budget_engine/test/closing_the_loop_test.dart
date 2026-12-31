import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

Movement put(int amount, Day on, Pocket to, {String? id}) => Movement(
    id: id ?? 'p$on$to',
    kind: MovementKind.transfer,
    date: on,
    amount: amount,
    from: Pocket.unallocated,
    to: to);

final paused = Project(
    id: 'moto',
    name: 'Moto',
    target: 500000,
    plannedMonthly: 30000,
    createdOn: Day(2026, 6, 1),
    status: ProjectStatus.paused,
    funding: FixedFunding(30000),
    milestones: [Milestone('Casque', 20000)]);

NewId ids() {
  var n = 0;
  return () => 'n${n++}';
}

void main() {
  group('reprise après une pause', () {
    final resumed = paused.copyWith(
        status: ProjectStatus.active, resumedOn: Day(2027, 4, 1));

    test('le projet repart avec le rythme prévu', () {
      final j = Journal([put(5000, Day(2026, 7, 1), paused.pocket)]);
      final f = forecastProject(resumed, j, Day(2027, 4, 10));
      expect(f.status, ForecastStatus.onTrack);
      expect(f.rate!.isPlanned, isTrue);
      expect(f.remaining, 495000);
    });
    test('les 35 jours comptent depuis la reprise', () {
      final j = Journal([]);
      expect(forecastProject(resumed, j, Day(2027, 5, 5)).status,
          ForecastStatus.onTrack);
      expect(forecastProject(resumed, j, Day(2027, 5, 6)).status,
          ForecastStatus.stalled);
    });
    test('sans cotisation prévue, seul l\'argent d\'après compte', () {
      final p = resumed.copyWith(plannedMonthly: 0);
      final j = Journal([
        put(90000, Day(2027, 3, 20), paused.pocket),
        put(4000, Day(2027, 4, 11), paused.pocket),
      ]);
      final rate = forecastProject(p, j, Day(2027, 5, 11)).rate!;
      expect((rate.amount, rate.days), (4000, 40));
    });
    test('copyWith garde tout le reste', () {
      expect(
          (resumed.id, resumed.name, resumed.target), ('moto', 'Moto', 500000));
      expect(resumed.createdOn, paused.createdOn);
      expect(resumed.activeSinceOn(Day(2027, 4, 10)), Day(2027, 4, 1));
      expect(paused.activeSinceOn(Day(2027, 4, 10)), Day(2026, 6, 1));
      expect(resumed.plannedMonthly, 30000);
      expect((resumed.funding as FixedFunding).amount, 30000);
      expect(resumed.milestones.single.name, 'Casque');
    });
  });

  group('échéances', () {
    Reserve at(Day due, Repeat repeat) =>
        Reserve(id: 'r', name: 'r', target: 10, due: due, repeat: repeat);

    test('le 31 ne glisse pas', () {
      var r = at(Day(2027, 3, 31), Repeat.quarterly);
      final dues = [for (var i = 0; i < 3; i++) (r = r.next()!).due];
      expect(dues, [Day(2027, 6, 30), Day(2027, 9, 30), Day(2027, 12, 31)]);
    });
    test('previous() annule next()', () {
      for (final r in [
        at(Day(2027, 3, 31), Repeat.quarterly),
        at(Day(2028, 2, 29), Repeat.yearly),
      ]) {
        final back = r.next()!.previous()!;
        expect((back.due, back.dueDay, back.repeat, back.target),
            (r.due, r.dueDay, r.repeat, r.target));
      }
      expect(at(Day(2027, 3, 31), Repeat.none).previous(), isNull);
    });
    test('jour voulu impossible', () {
      expect(
          () => Reserve(
              id: 'r', name: 'r', target: 1, due: Day(2027, 1, 1), dueDay: 32),
          throwsArgumentError);
    });
  });

  group('projet presque atteint', () {
    final day = Day(2027, 4, 10);
    int? given(Funding funding) {
      final p = paused.copyWith(status: ProjectStatus.active, funding: funding);
      return proposeAllocation(
              income: 200000,
              journal: Journal([
                Movement(
                    id: 'o',
                    kind: MovementKind.opening,
                    date: Day(2027, 1, 1),
                    amount: 495000,
                    to: Pocket.unallocated),
                put(495000, Day(2027, 1, 1), p.pocket),
              ]),
              envelopes: [],
              reserves: [],
              projects: [p],
              today: day,
              startDay: 1)
          .amounts[p.pocket];
    }

    test('jamais plus que ce qui manque', () {
      expect(given(FixedFunding(30000)), 5000);
      expect(given(PercentFunding(50)), 5000);
      expect(given(FixedFunding(2000)), 2000);
    });
  });

  group('fin du projet', () {
    final p = paused.copyWith(status: ProjectStatus.active);
    final on = Day(2027, 4, 10);
    final j = Journal([
      Movement(
          id: 'o',
          kind: MovementKind.opening,
          date: Day(2027, 1, 1),
          amount: 60000,
          to: p.pocket),
    ]);
    List<Movement> finish(int paid) =>
        finishProject(project: p, paid: paid, journal: j, on: on, newId: ids());

    test('le prix est une dépense, le reste revient à répartir', () {
      final after = j.adding(finish(45000));
      expect(after.balance(p.pocket), 0);
      expect(after.balance(Pocket.unallocated), 15000);
      expect(after.total, 15000);
      expect(finish(45000).map((m) => m.operationId).toSet(), hasLength(1));
      expect(finish(45000).first.kind, MovementKind.expense);
    });
    test('tout payé, ou rien', () {
      expect(finish(60000), hasLength(1));
      expect(j.adding(finish(0)).balance(Pocket.unallocated), 60000);
    });
    test('montant impossible', () {
      expect(() => finish(60001), throwsArgumentError);
      expect(() => finish(-1), throwsArgumentError);
    });
  });

  group('bilan du défi', () {
    const fun = Pocket.envelope('fun');
    final p = paused.copyWith(status: ProjectStatus.active);
    final c = Challenge(
        envelopeId: 'fun',
        week: Period(Day(2027, 4, 5), Day(2027, 4, 11)),
        reference: 5000,
        target: 4000);
    Journal journal(int held) => Journal([
          Movement(
              id: 'o',
              kind: MovementKind.opening,
              date: Day(2027, 4, 1),
              amount: 3500 + held,
              to: fun),
          Movement(
              id: 'e',
              kind: MovementKind.expense,
              date: Day(2027, 4, 6),
              amount: 3500,
              from: fun),
        ]);
    List<Movement> settle(int held, Day today) => settleChallenge(
        challenge: c,
        envelope: Envelope(
            id: 'fun', name: 'fun', position: 0, createdOn: Day(2027, 1, 1)),
        project: p,
        startDay: 1,
        journal: journal(held),
        today: today,
        newId: ids());

    test('la semaine doit être finie', () {
      expect(() => settle(9000, Day(2027, 4, 11)), throwsStateError);
      final m = settle(9000, Day(2027, 4, 12)).single;
      expect((m.amount, m.from, m.to), (1500, fun, p.pocket));
    });
    test('versement limité à l\'enveloppe, ou nul', () {
      expect(settle(1000, Day(2027, 5, 3)).single.amount, 1000);
      expect(settle(0, Day(2027, 5, 3)), isEmpty);
    });
  });
}
