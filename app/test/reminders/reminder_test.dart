import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milego/reminders/reminder_plan.dart' hide remindersOf;
import 'package:milego/reminders/reminder_plan.dart' as plan;

import '../support.dart';

final now = DateTime(2027, 4, 10, 12);

Reserve reserve(Day due, {String id = 'r', String name = 'Rentrée'}) =>
    Reserve(id: id, name: name, target: 90000, due: due);

PostponedPurchase wish(Day on, {String? name}) => PostponedPurchase(
  id: 'w',
  name: name,
  price: 5000,
  envelopeId: 'fun',
  remindOn: on,
);

BudgetSnapshot budget({
  List<Reserve> reserves = const [],
  List<PostponedPurchase> postponed = const [],
  List<Project> projects = const [],
  int saved = 0,
}) => BudgetSnapshot(
  envelopes: [envelope('fun', name: 'Loisirs')],
  reserves: reserves,
  postponed: postponed,
  projects: projects,
  journal: journalWith(
    held: {
      const Pocket.envelope('fun'): 20000,
      for (final p in projects) p.pocket: saved,
    },
  ),
);

Project moto(
  Day? deadline, {
  ProjectStatus status = ProjectStatus.active,
  List<Suspension> stops = const [],
}) => Project(
  id: 'moto',
  name: 'Moto',
  target: 90000,
  plannedMonthly: 0,
  createdOn: Day(2027, 4, 1),
  deadline: deadline,
  status: status,
  suspensions: stops,
);

/// Every budget also has the reminder of its backup.
List<Reminder> remindersOf(BudgetSnapshot s, DateTime now) => [
  for (final r in plan.remindersOf(s, now))
    if (r.asksPermission) r,
];

void main() {
  group('rappels à programmer', () {
    test('réserve dans 10 jours : à J-7 et J-1, à 9 h', () {
      final r = remindersOf(budget(reserves: [reserve(Day(2027, 4, 20))]), now);
      expect(
        [for (final x in r) (x.at, x.title)],
        [
          (DateTime(2027, 4, 13, 9), 'Rentrée arrive dans 7 jours'),
          (DateTime(2027, 4, 19, 9), 'Rentrée arrive demain'),
        ],
      );
      expect(r.map((x) => x.id).toSet(), hasLength(2));
    });

    test('réserve dans 3 jours : un rappel, échéance passée : aucun', () {
      expect(
        remindersOf(budget(reserves: [reserve(Day(2027, 4, 13))]), now),
        hasLength(1),
      );
      expect(
        remindersOf(budget(reserves: [reserve(Day(2027, 4, 9))]), now),
        isEmpty,
      );
    });

    test('un rappel de 9 h est passé à midi', () {
      expect(
        remindersOf(budget(reserves: [reserve(Day(2027, 4, 11))]), now),
        isEmpty,
      );
    });

    test('achat remis à plus tard : à 18 h, avec ou sans nom', () {
      final [named] = remindersOf(
        budget(postponed: [wish(Day(2027, 4, 12), name: 'Casque')]),
        now,
      );
      expect(named.at, DateTime(2027, 4, 12, 18));
      expect(named.title, 'Toujours envie de Casque ?');
      final [unnamed] = remindersOf(
        budget(postponed: [wish(Day(2027, 4, 12))]),
        now,
      );
      expect(unnamed.title, 'Ton achat remis à plus tard');
    });

    test('échéance d\'un projet : à J-7 et J-1, à 9 h', () {
      final r = remindersOf(budget(projects: [moto(Day(2027, 4, 20))]), now);
      expect(
        [for (final x in r) (x.at, x.title)],
        [
          (DateTime(2027, 4, 13, 9), 'Moto : plus que 7 jours'),
          (DateTime(2027, 4, 19, 9), "Moto : l'échéance est demain"),
        ],
      );
      expect(r.map((x) => x.id).toSet(), hasLength(2));
    });

    test('un projet suspendu garde ses rappels : le temps continue', () {
      final stop = Suspension(Day(2027, 4, 10), Day(2027, 5, 10));
      final p = moto(Day(2027, 4, 20), stops: [stop]);
      expect(remindersOf(budget(projects: [p]), now), hasLength(2));
    });

    test('rien pour un projet sans échéance, réuni, arrêté ou fini', () {
      final due = Day(2027, 4, 20);
      expect(remindersOf(budget(projects: [moto(null)]), now), isEmpty);
      expect(
        remindersOf(budget(projects: [moto(due)], saved: 90000), now),
        isEmpty,
      );
      for (final status in ProjectStatus.values) {
        if (status == ProjectStatus.active) continue;
        expect(
          remindersOf(budget(projects: [moto(due, status: status)]), now),
          isEmpty,
        );
      }
    });

    test('aucun montant dans les textes', () {
      final all = remindersOf(
        budget(
          reserves: [reserve(Day(2027, 5, 20))],
          postponed: [wish(Day(2027, 4, 12))],
          projects: [moto(Day(2027, 5, 20))],
        ),
        now,
      );
      expect(all, hasLength(5));
      for (final r in all) {
        expect('${r.title} ${r.body}', isNot(matches(RegExp(r'\d\s*F'))));
        expect('${r.title} ${r.body}', isNot(contains('000')));
      }
    });
  });

  testWidgets('reprogrammé seulement si les rappels changent', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(reserves: [reserve(Day(2027, 4, 20))]),
    );
    expect(app.reminders.calls.single, hasLength(3));
    await app.repository.record([
      movement(
        MovementKind.expense,
        500,
        from: const Pocket.envelope('fun'),
        on: testDay,
      ),
    ]);
    await tester.pumpAndSettle();
    expect(app.reminders.calls, hasLength(1));
    await app.repository.archiveReserve('r');
    await tester.pumpAndSettle();
    expect(app.reminders.calls.last, hasLength(1));
  });

  testWidgets('un budget effacé n\'a plus de rappel', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(reserves: [reserve(Day(2027, 4, 20))]),
    );
    await app.repository.replaceAll(BudgetSnapshot.empty);
    await tester.pumpAndSettle();
    expect(app.reminders.calls.last, isEmpty);
  });

  testWidgets('sans rappel, les anciens sont quand même effacés', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    expect(app.reminders.calls, [isEmpty]);
    expect(app.reminders.asked, 0);
  });

  testWidgets('permission demandée au premier rappel seulement', (
    tester,
  ) async {
    final app = await pumpApp(tester, snapshot: budget());
    await app.repository.saveReserve(reserve(Day(2027, 4, 20)));
    await tester.pumpAndSettle();
    expect(app.reminders.asked, 1);
    await app.repository.saveReserve(
      reserve(Day(2027, 6, 20), id: 'r2', name: 'Fête'),
    );
    await tester.pumpAndSettle();
    expect(app.reminders.asked, 1);
    expect(app.reminders.calls.last, hasLength(5));
  });

  testWidgets('pas de demande à l\'ouverture', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(reserves: [reserve(Day(2027, 4, 20))]),
    );
    expect(app.reminders.asked, 0);
  });

  testWidgets('une panne des rappels ne bloque rien, puis se rattrape', (
    tester,
  ) async {
    final app = await pumpApp(tester, snapshot: budget());
    app.reminders.fails = true;
    await app.repository.saveReserve(reserve(Day(2027, 4, 20)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect((await app.load()).reserves, hasLength(1));
    app.reminders.fails = false;
    await app.goTo(testDay.addDays(1));
    expect(app.reminders.calls.last, hasLength(3));
  });

  test('un rappel qui vient de passer est gardé une heure', () {
    final s = budget(reserves: [reserve(Day(2027, 4, 11))]);
    bool kept(int hour, int minute) =>
        remindersOf(s, DateTime(2027, 4, 10, hour, minute)).isNotEmpty;
    expect(kept(9, 2), isTrue);
    expect(kept(10, 0), isFalse);
  });

  test('un numéro reste le même quand les autres rappels passent', () {
    final s = budget(reserves: [reserve(Day(2027, 4, 20))]);
    final all = remindersOf(s, now);
    final later = remindersOf(s, DateTime(2027, 4, 15));
    expect(later.single.id, all.last.id);
  });

  test('programmer : garde ce qui est en retard, oublie le reste', () {
    Reminder at(int id, int hour) => Reminder(
      id: id,
      at: DateTime(2027, 4, 10, hour),
      title: '$id',
      body: '',
    );
    final changes = planChanges(
      [at(1, 9), at(2, 18)],
      pending: {1, 7},
      now: DateTime(2027, 4, 10, 9, 2),
    );
    expect(changes.cancel, {7});
    expect(changes.schedule.map((r) => r.id), [2]);
  });

  testWidgets('permission demandée après une première panne', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    app.reminders.fails = true;
    await app.repository.saveReserve(reserve(Day(2027, 4, 20)));
    await tester.pumpAndSettle();
    app.reminders
      ..fails = false
      ..asked = 0;
    await app.goTo(testDay.addDays(1));
    expect(app.reminders.asked, 1);
    await app.goTo(testDay.addDays(2));
    expect(app.reminders.asked, 1);
  });

  group('sauvegarde', () {
    BudgetSnapshot since({Day? exported, Day? later}) => budget().withSettings(
      BudgetSettings(exportedOn: exported, backupLaterOn: later),
    );

    test('30 jours après le début ou la dernière sauvegarde', () {
      expect(backupDueOn(since(), testDay), Day(2027, 5, 1));
      expect(
        backupDueOn(since(exported: Day(2027, 4, 5)), testDay),
        Day(2027, 5, 5),
      );
    });

    test('« Plus tard » repousse de 7 jours, sans jamais avancer', () {
      expect(
        backupDueOn(since(later: Day(2027, 5, 3)), testDay),
        Day(2027, 5, 10),
      );
      expect(
        backupDueOn(since(later: Day(2027, 4, 3)), testDay),
        Day(2027, 5, 1),
      );
    });

    test('rappel à 18 h, sans montant ni permission', () {
      final [r] = plan.remindersOf(since(), now);
      expect(r.at, DateTime(2027, 5, 1, 18));
      expect(r.title, 'Pense à sauvegarder ton budget');
      expect(r.asksPermission, isFalse);
      expect(plan.remindersOf(BudgetSnapshot.empty, now), isEmpty);
    });

    testWidgets('il ne demande pas la permission, une réserve oui', (
      tester,
    ) async {
      final app = await pumpApp(tester);
      await app.repository.replaceAll(budget());
      await tester.pumpAndSettle();
      expect(app.reminders.calls.last, hasLength(1));
      expect(app.reminders.asked, 0);
      await app.repository.saveReserve(reserve(Day(2027, 4, 20)));
      await tester.pumpAndSettle();
      expect(app.reminders.asked, 1);
    });
  });
}
