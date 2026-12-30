import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milego/reminders/reminder_plan.dart';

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
}) => BudgetSnapshot(
  envelopes: [envelope('fun', name: 'Loisirs')],
  reserves: reserves,
  postponed: postponed,
  journal: journalWith(held: {const Pocket.envelope('fun'): 20000}),
);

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

    test('aucun montant dans les textes', () {
      final all = remindersOf(
        budget(
          reserves: [reserve(Day(2027, 5, 20))],
          postponed: [wish(Day(2027, 4, 12))],
        ),
        now,
      );
      expect(all, hasLength(3));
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
    expect(app.reminders.calls.single, hasLength(2));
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
    expect(app.reminders.calls.last, isEmpty);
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
    final app = await pumpApp(tester, snapshot: budget());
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
    expect(app.reminders.calls.last, hasLength(4));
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
    expect(app.reminders.calls.last, hasLength(2));
  });
}
