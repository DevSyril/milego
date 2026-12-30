import 'package:budget_engine/budget_engine.dart' hide payReserve;
import 'package:budget_storage/budget_storage.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

final today = Day(2027, 4, 1);
const fun = Pocket.envelope('loisirs');

Envelope leisure(Leftover leftover) => Envelope(
  id: 'loisirs',
  name: 'Loisirs',
  position: 0,
  createdOn: today,
  leftover: leftover,
);

Project project(String id, {ProjectStatus status = ProjectStatus.active}) =>
    Project(
      id: id,
      name: id,
      target: 100000,
      plannedMonthly: 1000,
      createdOn: today,
      status: status,
    );

Challenge challenge(Day monday) => Challenge(
  envelopeId: 'loisirs',
  week: weekOf(monday),
  reference: 100,
  target: 80,
);

void main() {
  late BudgetRepository repo;
  setUp(() async => repo = await newRepository());

  test('tout est relu à l\'identique', () async {
    final full = fullSnapshot();
    await repo.record(full.journal.movements);
    for (final e in [...full.envelopes.reversed, ...full.archivedEnvelopes]) {
      await repo.saveEnvelope(e);
    }
    for (final e in full.archivedEnvelopes) {
      await repo.archiveEnvelope(e.id);
    }
    for (final r in [...full.reserves.reversed, ...full.archivedReserves]) {
      await repo.saveReserve(r);
    }
    for (final r in full.archivedReserves) {
      await repo.archiveReserve(r.id);
    }
    for (final p in full.projects.reversed) {
      await repo.saveProject(p);
    }
    for (final c in full.challenges.reversed) {
      await repo.saveChallenge(c.challenge, c.state);
    }
    for (final MapEntry(:key, :value) in full.refusedAdvice.entries) {
      await repo.refuseAdvice(key, value);
    }
    await repo.setStartDay(full.settings.startDay);
    await repo.markAdviceShown(full.settings.shown!, full.settings.shownOn!);
    await repo.closeEndedPeriods(Day(2027, 5, 1));

    final loaded = await repo.load();
    expect(loaded.settings.closedThrough, Day(2027, 4, 30));
    // Closing the periods may add movements: compare everything else.
    final count = full.journal.movements.length;
    expect(
      loaded.journal.movements.take(count).map(describeMovement),
      full.journal.movements.map(describeMovement).toList(),
    );
    expect(
      describe(loaded).sublist(loaded.journal.movements.length),
      describe(full).sublist(count),
    );
    expect(loaded.activeProject!.id, 'moto');
    expect(loaded.activeChallenge!.week.start, Day(2027, 4, 5));
  });
  test('moins de paliers après modification', () async {
    final p = fullSnapshot().projects[1];
    await repo.saveProject(p);
    await repo.saveProject(
      Project(
        id: p.id,
        name: p.name,
        target: p.target,
        plannedMonthly: p.plannedMonthly,
        createdOn: p.createdOn,
        milestones: p.milestones.sublist(0, 2),
      ),
    );
    final loaded = (await repo.load()).projects.single;
    expect(
      [for (final m in loaded.milestones) m.name],
      ['Palier 5', 'Palier 4'],
    );
  });
  test('archiver exige un solde nul', () async {
    await repo.saveEnvelope(leisure(Leftover.carryOver));
    await repo.record([opening(500, today), transfer(500, today, fun)]);
    await expectLater(repo.archiveEnvelope('loisirs'), throwsStateError);
    final spent = spend(from: fun, amount: 500, on: today, newId: newId);
    await repo.record(spent);
    await repo.archiveEnvelope('loisirs');
    var s = await repo.load();
    expect(s.envelopes, isEmpty);
    expect(s.archivedEnvelopes.single.name, 'Loisirs');

    await repo.undoOperation(spent.single.operationId);
    s = await repo.load();
    expect(s.envelopes.single.id, 'loisirs');
    await expectLater(repo.archiveEnvelope('?'), throwsArgumentError);
    await expectLater(repo.archiveReserve('?'), throwsArgumentError);
  });
  test('un seul projet actif', () async {
    await repo.saveProject(project('a'));
    await repo.saveProject(project('a'));
    await expectLater(repo.saveProject(project('b')), throwsStateError);
    await repo.saveProject(project('b', status: ProjectStatus.paused));
    expect((await repo.load()).projects, hasLength(2));
  });
  test('un seul défi en cours', () async {
    final first = challenge(Day(2027, 4, 5));
    final second = challenge(Day(2027, 4, 12));
    await repo.saveChallenge(first, ChallengeState.active);
    await expectLater(
      repo.saveChallenge(second, ChallengeState.active),
      throwsStateError,
    );
    await repo.saveChallenge(first, ChallengeState.settled);
    await repo.saveChallenge(second, ChallengeState.active);
    expect((await repo.load()).activeChallenge!.week, second.week);
  });

  group('fins de période', () {
    setUp(() async {
      await repo.saveProject(project('moto'));
      await repo.record([opening(10000, today), transfer(4000, today, fun)]);
    });
    Future<List<Movement>> closings() async => [
      for (final m in (await repo.load()).journal.movements)
        if (m.kind == MovementKind.closing) m,
    ];

    test('une seule clôture, même relancée', () async {
      await repo.saveEnvelope(leisure(Leftover.toProject));
      await repo.closeEndedPeriods(Day(2027, 5, 2));
      await repo.closeEndedPeriods(Day(2027, 5, 2));
      final closing = (await closings()).single;
      expect(closing.id, 'close:loisirs:2027-04-30');
      expect(closing.amount, 4000);
      expect((await repo.load()).settings.closedThrough, Day(2027, 5, 1));
    });
    test('horloge qui recule : rien ne change', () async {
      await repo.saveEnvelope(leisure(Leftover.toProject));
      await repo.closeEndedPeriods(Day(2027, 5, 2));
      final before = describe(await repo.load());
      await repo.closeEndedPeriods(Day(2027, 4, 20));
      expect(describe(await repo.load()), before);
    });
    test('changement de réglage sans effet sur le passé', () async {
      await repo.saveEnvelope(leisure(Leftover.carryOver));
      await repo.closeEndedPeriods(Day(2027, 5, 2));
      await repo.saveEnvelope(leisure(Leftover.toProject));
      await repo.closeEndedPeriods(Day(2027, 5, 20));
      expect(await closings(), isEmpty);
    });
  });

  group('payer une réserve', () {
    Reserve insurance(Repeat repeat) => Reserve(
      id: 'r',
      name: 'Assurance',
      target: 9000,
      due: Day(2027, 4, 15),
      repeat: repeat,
    );
    const pocket = Pocket.reserve('r');
    Future<void> prepare(Repeat repeat) async {
      await repo.saveReserve(insurance(repeat));
      await repo.record([opening(10000, today), transfer(9000, today, pocket)]);
    }

    Future<void> pay(Repeat repeat, int amount) => repo.payReserve(
      insurance(repeat),
      amount: amount,
      on: today,
      newId: newId,
    );

    test('annuelle : échéance suivante', () async {
      await prepare(Repeat.yearly);
      await pay(Repeat.yearly, 9000);
      final s = await repo.load();
      expect(s.reserves.single.due, Day(2028, 4, 15));
      expect(s.journal.balance(pocket), 0);
    });
    test('ponctuelle : archivée, puis rouverte si annulée', () async {
      await prepare(Repeat.none);
      await pay(Repeat.none, 8000);
      var s = await repo.load();
      expect(s.reserves, isEmpty);
      expect(s.archivedReserves.single.id, 'r');
      expect(s.journal.balance(Pocket.unallocated), 2000);
      final payment = s.journal.movements.firstWhere(
        (m) => m.kind == MovementKind.expense,
      );
      await repo.undoOperation(payment.operationId);
      s = await repo.load();
      expect(s.reserves.single.id, 'r');
      expect(s.journal.balance(pocket), 9000);
    });
    test('au-dessus du solde : base inchangée', () async {
      await prepare(Repeat.none);
      final before = describe(await repo.load());
      await expectLater(pay(Repeat.none, 9001), throwsArgumentError);
      expect(describe(await repo.load()), before);
    });
  });

  test('conseil refusé deux fois : la dernière date compte', () async {
    await repo.refuseAdvice('k', today);
    await repo.refuseAdvice('k', Day(2027, 4, 20));
    expect((await repo.load()).refusedAdvice, {'k': Day(2027, 4, 20)});
  });
  test('jour de début hors limites', () async {
    await expectLater(repo.setStartDay(0), throwsArgumentError);
    await expectLater(repo.setStartDay(32), throwsArgumentError);
  });

  test('le démarrage s\'enregistre en entier ou pas du tout', () async {
    final repo = await newRepository();
    final day = Day(2027, 4, 1);
    Envelope e(String id) =>
        Envelope(id: id, name: id, position: 0, createdOn: day);
    final opening = Movement(
      id: 'start',
      kind: MovementKind.opening,
      date: day,
      amount: 100,
      to: Pocket.unallocated,
    );
    await expectLater(
      repo.startBudget(movements: [opening], envelopes: [e('a'), e('a')]),
      throwsA(isA<DatabaseException>()),
    );
    expect((await repo.load()).journal.movements, isEmpty);
    await repo.startBudget(movements: [opening], envelopes: [e('a'), e('b')]);
    final s = await repo.load();
    expect(s.envelopes, hasLength(2));
    expect(s.journal.total, 100);
  });

  test('archiver une enveloppe termine son défi', () async {
    final repo = await newRepository();
    await repo.replaceAll(fullSnapshot());
    final s = await repo.load();
    final id = s.activeChallenge!.envelopeId;
    final pocket = Pocket.envelope(id);
    final left = s.journal.balance(pocket);
    if (left != 0) {
      await repo.record([
        Movement(
          id: 'empty',
          kind: MovementKind.adjustment,
          date: Day(2027, 6, 1),
          amount: left.abs(),
          from: left > 0 ? pocket : null,
          to: left > 0 ? null : pocket,
        ),
      ]);
    }
    await repo.archiveEnvelope(id);
    final after = await repo.load();
    expect(after.activeChallenge, isNull);
    expect(
      after.challenges.map((c) => c.state),
      contains(ChallengeState.dismissed),
    );
  });

  test('réordonner exige exactement les enveloppes actives', () async {
    final repo = await newRepository();
    for (final (i, id) in ['a', 'b', 'c'].indexed) {
      await repo.saveEnvelope(
        Envelope(id: id, name: id, position: i, createdOn: Day(2027, 4, 1)),
      );
    }
    await repo.reorderEnvelopes(['c', 'a', 'b']);
    expect((await repo.load()).envelopes.map((e) => e.id), ['c', 'a', 'b']);
    await expectLater(repo.reorderEnvelopes(['a', 'b']), throwsArgumentError);
    expect((await repo.load()).envelopes.map((e) => e.id), ['c', 'a', 'b']);
  });
}
