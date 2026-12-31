import 'package:budget_engine/budget_engine.dart'
    hide payReserve, settleChallenge;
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
    for (final m in full.media.reversed) {
      await repo.restoreMedia(m);
    }
    for (final c in full.challenges.reversed) {
      await repo.saveChallenge(c.challenge, c.state);
    }
    for (final MapEntry(:key, :value) in full.refusedAdvice.entries) {
      await repo.refuseAdvice(key, value);
    }
    await repo.setStartDay(full.settings.startDay);
    await repo.markAdviceShown(full.settings.shown!, full.settings.shownOn!);
    await repo.reconcileBudget([], full.settings.reconciledOn!);
    for (final p in full.postponed.reversed) {
      await repo.postpone(p);
    }
    await repo.setLocked(full.settings.isLocked);
    await repo.setHidesAmounts(full.settings.hidesAmounts);
    await repo.markExported(full.settings.exportedOn!);
    await repo.postponeBackup(full.settings.backupLaterOn!);
    for (final u in full.usage) {
      await repo.recordUsage(u);
    }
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
    expect(loaded.mainProject!.id, 'moto');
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

  group('la boucle', () {
    final moto = project('moto').pocket;
    Future<void> fund(Pocket to) =>
        repo.record([opening(5000, today), transfer(5000, today, to)]);

    test('un défi se règle une seule fois', () async {
      await repo.saveEnvelope(leisure(Leftover.carryOver));
      await repo.saveProject(project('moto'));
      await fund(fun);
      final c = challenge(Day(2027, 4, 5));
      await repo.saveChallenge(c, ChallengeState.active);
      List<Movement> transferred() => [
        Movement(
          id: newId(),
          kind: MovementKind.transfer,
          date: Day(2027, 4, 12),
          amount: 100,
          from: fun,
          to: moto,
        ),
      ];
      await repo.settleChallenge(c, transferred());
      await expectLater(
        repo.settleChallenge(c, transferred()),
        throwsStateError,
      );
      final s = await repo.load();
      expect(s.journal.balance(moto), 100);
      expect(s.challenges.single.state, ChallengeState.settled);
    });

    test('la fin d\'un projet est tout ou rien', () async {
      final p = project('moto');
      await repo.saveProject(p);
      await fund(moto);
      final done = p.copyWith(status: ProjectStatus.completed);
      final twice = opening(1, today);
      await expectLater(
        repo.closeProject(done, [twice, twice]),
        throwsA(isA<StorageException>()),
      );
      expect((await repo.load()).mainProject, isNotNull);

      final end = finishProject(
        project: p,
        paid: 3000,
        journal: (await repo.load()).journal,
        on: today,
        newId: newId,
      );
      await repo.closeProject(done, end);
      var s = await repo.load();
      expect(s.mainProject, isNull);
      expect(s.journal.balance(Pocket.unallocated), 2000);

      await repo.revert(undo: [end.first.operationId], project: p);
      s = await repo.load();
      expect(s.mainProject!.id, 'moto');
      expect(s.journal.balance(moto), 5000);
    });

    test('annuler un paiement remet l\'échéance', () async {
      final r = Reserve(
        id: 'r',
        name: 'Taxe',
        target: 5000,
        due: Day(2027, 5, 31),
        repeat: Repeat.quarterly,
      );
      await repo.saveReserve(r);
      await fund(r.pocket);
      final id = await repo.payReserve(
        r,
        amount: 5000,
        on: today,
        newId: newId,
      );
      expect((await repo.load()).reserves.single.due, Day(2027, 8, 31));
      await repo.revert(undo: [id], reserve: r);
      final s = await repo.load();
      expect(s.reserves.single.due, r.due);
      expect(s.journal.balance(r.pocket), 5000);
    });

    test('un achat remis à plus tard disparaît une fois fait', () async {
      final wait = PostponedPurchase(
        id: 'w',
        price: 700,
        envelopeId: 'loisirs',
        remindOn: Day(2027, 4, 3),
      );
      await repo.saveEnvelope(leisure(Leftover.carryOver));
      await fund(fun);
      await repo.postpone(wait);
      final same = opening(1, today);
      await expectLater(
        repo.recordPurchase([same, same], postponedId: 'w'),
        throwsA(isA<StorageException>()),
      );
      expect((await repo.load()).postponed.single.price, 700);
      await repo.recordPurchase(
        spend(from: fun, amount: 700, on: today, newId: newId),
        postponedId: 'w',
      );
      expect((await repo.load()).postponed, isEmpty);

      await repo.postpone(wait);
      await repo.dropPostponed('w');
      await repo.dropPostponed('w');
      expect((await repo.load()).postponed, isEmpty);
    });

    test('faire le point retient sa date, même sans écart', () async {
      await repo.reconcileBudget([], today);
      expect((await repo.load()).settings.reconciledOn, today);
    });

    test('prix impossible', () {
      expect(
        () => PostponedPurchase(
          id: 'w',
          price: 0,
          envelopeId: 'e',
          remindOn: today,
        ),
        throwsArgumentError,
      );
    });
  });

  group('plusieurs projets', () {
    late BudgetRepository repo;
    setUp(() async => repo = await newRepository());
    Project p(String id, {int month = 1, ProjectStatus? status}) => Project(
      id: id,
      name: id,
      target: 1000,
      plannedMonthly: 0,
      createdOn: Day(2027, month, 1),
      status: status ?? ProjectStatus.active,
    );
    Future<List<String>> active() async => [
      for (final p in (await repo.load()).activeProjects) p.id,
    ];

    test('le premier créé reste principal, même plus récent', () async {
      await repo.saveProject(p('a', month: 3));
      await repo.saveProject(p('b', month: 2));
      await repo.saveProject(p('c', month: 1));
      expect(await active(), ['a', 'c', 'b']);
      await repo.setMainProject('b');
      expect(await active(), ['b', 'c', 'a']);
    });

    test('trois actifs au plus, les pauses ne comptent pas', () async {
      for (final id in ['a', 'b', 'c']) {
        await repo.saveProject(p(id));
      }
      await expectLater(repo.saveProject(p('d')), throwsStateError);
      expect((await repo.load()).projects, hasLength(3));
      await repo.saveProject(p('b', status: ProjectStatus.paused));
      await repo.saveProject(p('d'));
      expect(await active(), ['a', 'c', 'd']);
      await expectLater(repo.saveProject(p('b')), throwsStateError);
      // One that is already active can still change.
      await repo.saveProject(p('d', month: 4));
    });

    test('la place prise est gardée quand l\'autre reprend', () async {
      await repo.saveProject(p('a'));
      await repo.saveProject(p('b', month: 2));
      await repo.saveProject(p('a', status: ProjectStatus.paused));
      expect(await active(), ['b']);
      await repo.saveProject(p('a'));
      expect(await active(), ['b', 'a']);
    });

    test('annuler la fin du principal lui rend sa place', () async {
      await repo.saveProject(p('a'));
      await repo.saveProject(p('b'));
      await repo.closeProject(p('a', status: ProjectStatus.completed), []);
      expect(await active(), ['b']);
      await repo.revert(project: p('a'));
      expect(await active(), ['a', 'b']);
    });
  });

  group('suspension du principal', () {
    late BudgetRepository repo;
    final april = Day(2027, 4, 10);
    final may = Day(2027, 5, 10);
    Project p(String id, {int month = 1, Suspension? stop}) => Project(
      id: id,
      name: id,
      target: 1000,
      plannedMonthly: 0,
      createdOn: Day(2027, month, 1),
      suspensions: [?stop],
    );
    setUp(() async {
      repo = await newRepository();
      await repo.saveProject(p('a', month: 3));
      await repo.saveProject(p('c', month: 2));
      await repo.saveProject(p('b'));
      await repo.saveProject(p('a', month: 3, stop: Suspension(april, may)));
    });

    test('le plus ancien des autres le remplace jusqu\'à la reprise', () async {
      final s = await repo.load();
      expect(s.mainProjectOn(april)!.id, 'b');
      expect(
        [for (final p in s.activeProjectsOn(april)) p.id],
        ['b', 'c', 'a'],
      );
      expect(s.mainProjectOn(may)!.id, 'a');
      expect([for (final p in s.activeProjectsOn(may)) p.id], ['a', 'b', 'c']);
      expect(s.settings.mainProjectId, 'a');
    });
    test('seul, il reste principal', () async {
      for (final id in ['b', 'c']) {
        await repo.saveProject(p(id).pause(april));
      }
      expect((await repo.load()).mainProjectOn(april)!.id, 'a');
    });
    test('il garde sa place parmi les trois', () async {
      await expectLater(repo.saveProject(p('d')), throwsStateError);
    });
    test('les restes vont à son remplaçant', () async {
      await repo.record([opening(5000, Day(2027, 4, 1))]);
      await repo.saveEnvelope(
        Envelope(
          id: 'fun',
          name: 'Loisirs',
          position: 0,
          createdOn: Day(2027, 4, 1),
          leftover: Leftover.toProject,
        ),
      );
      await repo.record([
        transfer(5000, Day(2027, 4, 1), const Pocket.envelope('fun')),
      ]);
      await repo.closeEndedPeriods(Day(2027, 5, 1));
      final journal = (await repo.load()).journal;
      expect(journal.balance(const Pocket.project('b')), 5000);
    });
    test('un reste d\'avant l\'arrêt va encore au principal', () async {
      await repo.saveProject(
        p('a', month: 3, stop: Suspension(Day(2027, 5, 1), Day(2027, 6, 1))),
      );
      await repo.record([opening(5000, Day(2027, 4, 1))]);
      await repo.saveEnvelope(
        Envelope(
          id: 'fun',
          name: 'Loisirs',
          position: 0,
          createdOn: Day(2027, 4, 1),
          leftover: Leftover.toProject,
        ),
      );
      await repo.record([
        transfer(5000, Day(2027, 4, 1), const Pocket.envelope('fun')),
      ]);
      await repo.closeEndedPeriods(Day(2027, 5, 1));
      final journal = (await repo.load()).journal;
      expect(journal.balance(const Pocket.project('a')), 5000);
    });
  });

  group('photos et vidéos', () {
    late BudgetRepository repo;
    setUp(() async {
      repo = await newRepository();
      await repo.saveProject(project('moto'));
    });
    test('annuler un retrait ne dépasse pas la limite', () async {
      await repo.addMedia('moto', [
        for (var i = 0; i < maxProjectMedia; i++) ('m$i', MediaKind.photo),
      ]);
      final first = (await repo.load()).mediaOf('moto').first;
      await repo.removeMedia(first.id);
      await repo.addMedia('moto', [('new', MediaKind.photo)]);
      await expectLater(repo.restoreMedia(first), throwsStateError);
      expect((await repo.load()).media, hasLength(maxProjectMedia));
    });
    Future<List<String>> ids() async => [
      for (final m in (await repo.load()).mediaOf('moto')) m.id,
    ];

    test('dix au plus, sinon rien n\'est écrit', () async {
      await repo.addMedia('moto', [
        for (var i = 0; i < 9; i++) ('m$i', MediaKind.photo),
      ]);
      await expectLater(
        repo.addMedia('moto', [('x', MediaKind.photo), ('y', MediaKind.video)]),
        throwsStateError,
      );
      expect(await ids(), hasLength(9));
      await repo.addMedia('moto', [('x', MediaKind.video)]);
      expect((await ids()).last, 'x');
    });
    test('retirer, puis annuler, rend le même ordre', () async {
      await repo.addMedia('moto', [
        for (final id in ['c', 'a', 'b']) (id, MediaKind.photo),
      ]);
      final a = (await repo.load()).media[1];
      await repo.removeMedia('a');
      expect(await ids(), ['c', 'b']);
      await repo.restoreMedia(a);
      expect(await ids(), ['c', 'a', 'b']);
    });
    test('un ajout après un retrait va à la fin', () async {
      await repo.addMedia('moto', [
        for (final id in ['c', 'a', 'b']) (id, MediaKind.photo),
      ]);
      await repo.removeMedia('c');
      await repo.addMedia('moto', [('d', MediaKind.photo)]);
      expect(await ids(), ['a', 'b', 'd']);
    });
    test('changer le projet garde ses médias', () async {
      await repo.addMedia('moto', [('a', MediaKind.photo)]);
      await repo.saveProject(project('moto').copyWith(name: 'Zem'));
      expect(await ids(), ['a']);
    });
    test('un nom de fichier ne peut pas être un chemin', () {
      for (final id in ['', '../a', 'a/b', 'a.db', 'a' * 65]) {
        expect(
          () => ProjectMedia(
            id: id,
            projectId: 'moto',
            kind: MediaKind.photo,
            position: 0,
          ),
          throwsArgumentError,
          reason: id,
        );
      }
    });
  });
}
