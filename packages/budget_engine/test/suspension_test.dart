import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

final created = Day(2027, 4, 1);
final today = Day(2027, 4, 10);
const pocket = Pocket.project('moto');

Project project({
  int planned = 30000,
  int target = 100000,
  List<Suspension> suspensions = const [],
  Funding? funding,
}) =>
    Project(
        id: 'moto',
        name: 'Moto',
        target: target,
        plannedMonthly: planned,
        createdOn: created,
        suspensions: suspensions,
        funding: funding);

Movement move(int amount, Day on, {Pocket? from, Pocket? to, String? id}) =>
    Movement(
        id: id ?? 'm$on$to$from',
        kind: MovementKind.transfer,
        date: on,
        amount: amount,
        from: from ?? Pocket.unallocated,
        to: to ?? pocket);

/// 60 000 F are missing: 60 days at the planned pace.
final journal = Journal([move(40000, created)]);

void main() {
  final now = Suspension(today, Day(2027, 5, 10));
  final later = Suspension(Day(2027, 4, 20), Day(2027, 5, 20));

  group('valeurs refusées', () {
    test('une suspension qui ne dure pas', () {
      expect(() => Suspension(today, today), throwsArgumentError);
      expect(() => Suspension(today, today.addDays(-1)), throwsArgumentError);
    });
    test('deux suspensions qui se chevauchent', () {
      expect(() => project(suspensions: [now, later]), throwsArgumentError);
    });
    test('deux suspensions qui se touchent sont admises, triées', () {
      final next = Suspension(now.until, now.until.addDays(3));
      expect(project(suspensions: [next, now]).suspensions, [now, next]);
    });
  });

  group('jours suspendus', () {
    test('la reprise est le premier jour de marche', () {
      final p = project(suspensions: [now]);
      expect(p.isSuspendedOn(today.addDays(-1)), isFalse);
      expect(p.isSuspendedOn(today), isTrue);
      expect(p.isSuspendedOn(Day(2027, 5, 9)), isTrue);
      expect(p.isSuspendedOn(Day(2027, 5, 10)), isFalse);
      expect(p.isRunningOn(Day(2027, 5, 9)), isFalse);
      expect(p.isRunningOn(Day(2027, 5, 10)), isTrue);
      expect(p.isActive, isTrue);
    });
    test('suspensionOn donne celle en cours, sinon celle à venir', () {
      expect(project(suspensions: [now]).suspensionOn(today), now);
      expect(project(suspensions: [later]).suspensionOn(today), later);
      expect(project(suspensions: [now]).suspensionOn(now.until), isNull);
    });
  });

  group('date d\'arrivée', () {
    test('comptée depuis la reprise pendant l\'arrêt', () {
      final f = forecastProject(project(suspensions: [now]), journal, today);
      expect(f.status, ForecastStatus.suspended);
      expect(f.arrival, Day(2027, 5, 10).addDays(60));
      expect(f.arrivalOf(30000), Day(2027, 5, 10).addDays(30));
      expect(f.daysLost(30000), 30);
      expect(f.daysGained(30000), 30);
    });
    test('repoussée par une suspension à venir', () {
      final f = forecastProject(project(suspensions: [later]), journal, today);
      expect(f.status, ForecastStatus.onTrack);
      expect(f.arrival, today.addDays(90));
      // Ten days of saving come before it.
      expect(f.arrivalOf(10000), Day(2027, 4, 20));
      expect(f.arrivalOf(11000), Day(2027, 5, 21));
    });
    test('inchangée par une suspension qui commence après', () {
      final s = Suspension(today.addDays(61), today.addDays(90));
      final f = forecastProject(project(suspensions: [s]), journal, today);
      expect(f.arrival, today.addDays(60));
      // The purchase pushes the arrival past the suspension.
      expect(f.daysLost(5000), 5 + 29);
    });
    test('inconnue sans cotisation prévue', () {
      final f = forecastProject(
          project(planned: 0, suspensions: [now]), journal, today);
      expect(f.status, ForecastStatus.suspended);
      expect(f.arrival, isNull);
      expect(f.arrivalOf(1), isNull);
      expect(f.daysLost(1000), isNull);
    });
    test('un objectif réuni le reste', () {
      final f = forecastProject(
          project(target: 40000, suspensions: [now]), journal, today);
      expect(f.status, ForecastStatus.reached);
    });
    test('après 40 jours d\'arrêt, le projet repart comme un neuf', () {
      final s = Suspension(today, today.addDays(40));
      final p = project(suspensions: [s]);
      final back = s.until.addDays(1);
      final f = forecastProject(p, journal, back);
      expect(f.status, ForecastStatus.onTrack);
      expect(f.rate!.isPlanned, isTrue);
      expect(p.activeSinceOn(back), s.until);
      expect(p.activeSinceOn(today), created);
      expect(needsPlan(project(planned: 0, suspensions: [s]), journal, back),
          true);
    });
  });

  group('changements', () {
    test('suspendre, puis reprendre plus tôt', () {
      final p = project().suspend(today, now.until, today: today);
      expect(p.suspensions, [now]);
      final early = p.endSuspension(Day(2027, 4, 20));
      expect(early.suspensions, [Suspension(today, Day(2027, 4, 20))]);
      expect(early.isRunningOn(Day(2027, 4, 20)), isTrue);
    });
    test('reprendre le premier jour, ou avant, retire la suspension', () {
      expect(project(suspensions: [now]).endSuspension(today).suspensions,
          isEmpty);
      expect(project(suspensions: [later]).endSuspension(today).suspensions,
          isEmpty);
    });
    test('sans suspension en cours, rien ne change', () {
      expect(project(suspensions: [now]).endSuspension(now.until).suspensions,
          [now]);
    });
    test('pas de début dans le passé', () {
      expect(
          () => project().suspend(today.addDays(-1), now.until, today: today),
          throwsArgumentError);
    });
    test('la date de reprise change, le début reste', () {
      final day = Day(2027, 4, 15);
      final p = project(suspensions: [now])
          .suspend(today, Day(2027, 6, 1), today: day);
      expect(p.suspensions, [Suspension(today, Day(2027, 6, 1))]);
    });
    test('une nouvelle remplace celle à venir et garde les anciennes', () {
      final old = Suspension(Day(2027, 4, 2), Day(2027, 4, 5));
      final p = project(suspensions: [old, later])
          .suspend(today, now.until, today: today);
      expect(p.suspensions, [old, now]);
    });
    test('mettre en pause y met fin, reprendre repart du jour', () {
      final day = Day(2027, 4, 15);
      final p = project(suspensions: [now]).pause(day);
      expect(p.status, ProjectStatus.paused);
      final again = p.resume(day.addDays(1));
      expect(again.isRunningOn(day.addDays(1)), isTrue);
      expect(again.resumedOn, day.addDays(1));
      expect(again.activeSinceOn(day.addDays(1)), day.addDays(1));
    });
    test('copyWith garde la description et les suspensions', () {
      final p = project(suspensions: [now]).copyWith(description: 'Une Honda.');
      final renamed = p.copyWith(name: 'Zem');
      expect(renamed.description, 'Une Honda.');
      expect(renamed.suspensions, [now]);
      expect(project().description, '');
    });
  });

  group('revenu', () {
    final income = Journal([
      Movement(
          id: 'o',
          kind: MovementKind.opening,
          date: created,
          amount: 1000,
          to: Pocket.unallocated)
    ]);
    AllocationProposal propose(Project p, Day on, {bool next = false}) =>
        proposeAllocation(
            income: 50000,
            journal: income,
            envelopes: const [],
            reserves: const [],
            projects: [p],
            today: on,
            startDay: 1,
            forNextMonth: next);

    for (final funding in [FixedFunding(20000), PercentFunding(40)]) {
      test('rien pendant l\'arrêt : ${funding.runtimeType}', () {
        final p = project(suspensions: [now], funding: funding);
        final proposal = propose(p, today);
        expect(proposal.amounts, isEmpty);
        expect(proposal.unallocatedAfter, 51000);
        expect(propose(p, now.until).amounts[pocket], 20000);
      });
    }
    test('le mois prochain compte si le projet a repris', () {
      final s = Suspension(today, Day(2027, 5, 1));
      final p = project(suspensions: [s], funding: FixedFunding(20000));
      final proposal = propose(p, Day(2027, 4, 28), next: true);
      expect(proposal.amounts[pocket], 20000);
    });
  });

  group('restes d\'enveloppe', () {
    final fun = Envelope(
        id: 'fun',
        name: 'Loisirs',
        position: 0,
        createdOn: created,
        leftover: Leftover.toProject);
    List<Movement> close(Project p) => closePeriods(
        envelopes: [fun],
        projectOn: (_) => p,
        journal: Journal([move(5000, created, to: fun.pocket)]),
        closedThrough: created.addDays(-1),
        today: Day(2027, 5, 20),
        startDay: 1);

    test('une période finie pendant l\'arrêt va dans « À répartir »', () {
      final m = close(project(suspensions: [now])).single;
      expect((m.date, m.to), (Day(2027, 4, 30), Pocket.unallocated));
    });
    test('une période finie avant l\'arrêt va au projet', () {
      final s = Suspension(Day(2027, 5, 2), Day(2027, 6, 1));
      expect(close(project(suspensions: [s])).single.to, pocket);
    });
  });

  test('le coach se tait pendant l\'arrêt', () {
    final fun = Envelope(
        id: 'fun', name: 'Loisirs', position: 0, createdOn: Day(2027, 1, 1));
    final j = Journal([
      move(20000, Day(2027, 5, 1), to: fun.pocket),
      Movement(
          id: 'x',
          kind: MovementKind.expense,
          date: Day(2027, 5, 2),
          amount: 1000,
          from: fun.pocket),
    ]);
    List<AdviceRule> rules(Project p) => [
          for (final a in evaluateRules(
              journal: j,
              envelopes: [fun],
              reserves: const [],
              project: p,
              today: Day(2027, 5, 29),
              startDay: 1))
            a.rule
        ];
    final long = Suspension(Day(2027, 5, 28), Day(2027, 8, 1));
    expect(rules(project()),
        containsAll([AdviceRule.stalledProject, AdviceRule.likelyLeftover]));
    expect(
        rules(project(suspensions: [long])),
        isNot(anyOf(contains(AdviceRule.stalledProject),
            contains(AdviceRule.likelyLeftover))));
  });
}
