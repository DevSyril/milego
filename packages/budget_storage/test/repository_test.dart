import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

final today = Day(2027, 4, 1);
const fun = Pocket.envelope('fun');
const moto = Pocket.project('moto');

void main() {
  test('réglages de protection et mesures', () async {
    final repo = await newRepository();
    await repo.setLocked(true);
    await repo.setHidesAmounts(true);
    await repo.postponeBackup(Day(2027, 4, 2));
    await repo.recordUsage(
      UsageEvent(UsageKind.entry, Day(2027, 4, 3), millis: 4000),
    );
    await repo.recordUsage(UsageEvent(UsageKind.afford, Day(2027, 4, 3)));
    var s = await repo.load();
    expect((s.settings.isLocked, s.settings.hidesAmounts), (true, true));
    expect(s.settings.backupLaterOn, Day(2027, 4, 2));
    expect(
      [for (final u in s.usage) (u.kind, u.millis)],
      [(UsageKind.entry, 4000), (UsageKind.afford, null)],
    );
    await repo.markExported(Day(2027, 4, 9));
    s = await repo.load();
    expect(s.settings.exportedOn, Day(2027, 4, 9));
    expect(s.settings.backupLaterOn, isNull);
  });

  test(
    'dépense oubliée : la clôture rend l\'argent, puis annulation',
    () async {
      final db = BudgetDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = BudgetRepository(db);
      const fun = Pocket.envelope('fun');
      final april30 = Day(2027, 4, 30);
      await repo.record([
        Movement(
          id: 'o',
          kind: MovementKind.opening,
          date: Day(2027, 4, 1),
          amount: 3000,
          to: fun,
        ),
        Movement(
          id: 'c',
          kind: MovementKind.closing,
          date: april30,
          amount: 3000,
          from: fun,
          to: Pocket.unallocated,
        ),
      ]);
      final corrections = await repo.recordExpense(
        Movement(
          id: 'e',
          kind: MovementKind.expense,
          date: april30,
          amount: 3000,
          from: fun,
        ),
      );
      var j = (await repo.load()).journal;
      expect(j.movements.map((m) => m.id), ['o', 'e']);
      expect((j.balance(fun), j.balance(Pocket.unallocated)), (0, 0));
      await repo.revert(
        undo: ['e'],
        closings: [for (final c in corrections) c.before],
      );
      j = (await repo.load()).journal;
      expect((j.balance(fun), j.balance(Pocket.unallocated)), (0, 3000));
    },
  );

  late BudgetRepository repo;
  setUp(() async => repo = await newRepository());

  test('base neuve', () async {
    final s = await repo.load();
    expect(describe(s), describe(BudgetSnapshot.empty));
    expect(s.journal.movements, isEmpty);
    expect(s.settings.startDay, 1);
    expect(s.activeProject, isNull);
    expect(s.activeChallenge, isNull);
  });
  test('mouvements restitués à l\'identique, dans l\'ordre', () async {
    final movements = fullSnapshot().journal.movements;
    await repo.record(movements.sublist(0, 3));
    await repo.record(movements.sublist(3));
    final loaded = (await repo.load()).journal.movements;
    expect(
      loaded.map(describeMovement),
      movements.map(describeMovement).toList(),
    );
  });
  test('identifiant déjà pris : rien n\'est enregistré', () async {
    await repo.record([opening(100, today)]);
    final first = (await repo.load()).journal.movements.single;
    await expectLater(
      repo.record([opening(5, today), first]),
      throwsA(anything),
    );
    expect((await repo.load()).journal.total, 100);
  });
  test('annuler un achat complété par le projet', () async {
    await repo.record([
      opening(98000, today),
      transfer(5000, today, fun),
      transfer(90000, today, moto),
    ]);
    final before = (await repo.load()).journal;
    final envelope = fullSnapshot().envelopes[1];
    final manual = Envelope(
      id: envelope.id,
      name: envelope.name,
      position: 0,
      createdOn: today,
    );
    final project = fullSnapshot().projects[1];
    final purchase = buy(
      plan: checkAffordability(
        price: 20000,
        envelope: manual,
        journal: before,
        project: project,
        today: today,
        startDay: 1,
      ),
      envelope: manual,
      project: project,
      on: today,
      newId: newId,
    );
    await repo.record(purchase);
    expect((await repo.load()).journal.balance(moto), 78000);
    await repo.undoOperation(purchase.first.operationId);
    final after = (await repo.load()).journal;
    expect(after.balance(moto), 90000);
    expect(after.balance(fun), 5000);
    expect(after.balance(Pocket.unallocated), 3000);
  });
  test('modifier un mouvement garde sa place', () async {
    final movements = [for (var i = 1; i <= 3; i++) opening(i, today)];
    await repo.record(movements);
    await repo.replaceMovement(
      Movement(
        id: movements[1].id,
        kind: MovementKind.opening,
        date: Day(2027, 3, 1),
        amount: 50,
        to: Pocket.unallocated,
        note: 'corrigé',
      ),
    );
    final loaded = (await repo.load()).journal.movements;
    expect([for (final m in loaded) m.amount], [1, 50, 3]);
    expect(loaded[1].note, 'corrigé');
    expect(loaded[1].date, Day(2027, 3, 1));
  });
  test('mouvement ou opération inconnus', () async {
    await expectLater(repo.undoOperation('?'), throwsArgumentError);
    await expectLater(
      repo.replaceMovement(opening(1, today)),
      throwsArgumentError,
    );
  });
  test('suivi : jamais d\'écriture à moitié visible', () async {
    final counts = <int>[];
    final sub = repo.watch().listen(
      (s) => counts.add(s.journal.movements.length),
    );
    await pumpUntil(() => counts.isNotEmpty);
    await repo.record([for (var i = 0; i < 3; i++) opening(1, today)]);
    await pumpUntil(() => counts.last == 3);
    await repo.record([opening(1, today)]);
    await pumpUntil(() => counts.last == 4);
    await sub.cancel();
    expect(counts.toSet(), {0, 3, 4});
  });
  test('5 000 mouvements chargés en moins de 500 ms', () async {
    await repo.record([for (var i = 0; i < 5000; i++) opening(1, today)]);
    await repo.load();
    final watch = Stopwatch()..start();
    final s = await repo.load();
    expect(s.journal.total, 5000);
    expect(watch.elapsedMilliseconds, lessThan(500));
  });

  test('revenir en arrière est tout ou rien', () async {
    final repo = await newRepository();
    Movement income(String id, int amount) => Movement(
      id: id,
      kind: MovementKind.income,
      date: Day(2027, 4, 1),
      amount: amount,
      to: Pocket.unallocated,
    );
    await repo.record([income('a', 1), income('b', 2), income('c', 4)]);
    await repo.revert(
      undo: ['a'],
      restore: [income('d', 8)],
      replace: income('b', 16),
    );
    expect((await repo.load()).journal.total, 28);
    await expectLater(repo.revert(undo: ['b', 'nope']), throwsArgumentError);
    expect((await repo.load()).journal.total, 28);
  });
}

Future<void> pumpUntil(bool Function() ready) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (!ready()) {
    if (DateTime.now().isAfter(deadline)) fail('No update received');
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}
