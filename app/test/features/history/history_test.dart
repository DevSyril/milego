import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/features/history/history_view.dart';

import '../../support.dart';

const nb = '\u202F';

void main() {
  final food = envelope('food', name: 'Alimentation');
  final fun = envelope('fun', name: 'Loisirs', position: 1);

  Movement give(Envelope e, int amount, {String? op, Day? on}) => movement(
    MovementKind.allocation,
    amount,
    from: Pocket.unallocated,
    to: e.pocket,
    operationId: op,
    on: on,
  );
  Movement spent(Envelope e, int amount, {String? id, Day? on, String? note}) =>
      movement(
        MovementKind.expense,
        amount,
        from: e.pocket,
        id: id,
        on: on,
        note: note,
      );
  final salary = [
    movement(MovementKind.income, 9000, to: Pocket.unallocated, id: 'pay'),
    give(food, 5000, op: 'pay'),
    give(fun, 3000, op: 'pay'),
  ];

  test('une ligne par opération, la plus récente d\'abord', () {
    final s = BudgetSnapshot(
      envelopes: [food],
      archivedEnvelopes: [fun],
      journal: Journal([
        movement(MovementKind.opening, 100, to: Pocket.unallocated),
        ...salary,
        spent(fun, 1500, on: Day(2027, 4, 8), note: 'ciné'),
        spent(food, 200, on: Day(2027, 4, 2)),
        movement(
          MovementKind.closing,
          500,
          from: fun.pocket,
          to: Pocket.unallocated,
          on: Day(2027, 4, 30),
        ),
      ]),
    );
    final entries = historyOf(s);
    expect(
      [for (final e in entries) (e.title, e.amount, e.removable)],
      [
        ('Fin de période : Loisirs → À répartir', 500, false),
        ('Loisirs', -1500, true),
        ('Alimentation', -200, true),
        ('Argent reçu', 9000, true),
        ('Argent de départ', 100, false),
      ],
    );
    expect(entries[1].note, 'ciné');
    expect(entries.map((e) => e.editable != null), [
      false,
      true,
      true,
      false,
      false,
    ]);
  });

  Future<TestApp> open(
    WidgetTester tester,
    List<Movement> movements, {
    double textScale = 1,
  }) async {
    final app = await pumpApp(
      tester,
      textScale: textScale,
      snapshot: BudgetSnapshot(
        envelopes: [food, fun],
        journal: Journal(movements),
      ),
    );
    await app.tap(find.byIcon(Icons.receipt_long_outlined));
    return app;
  }

  testWidgets('supprimer une dépense, puis annuler', (tester) async {
    final app = await open(tester, [
      ...salary,
      spent(food, 700, id: 'zem', note: 'zem'),
    ]);
    await app.tap(find.byTooltip('Actions').first);
    await app.tapText('Supprimer');
    expect((await app.load()).journal.balance(food.pocket), 5000);
    await app.tapText('Annuler');
    final m = (await app.load()).journal.movements.last;
    expect((m.id, m.amount, m.note), ('zem', 700, 'zem'));
  });

  testWidgets('modifier garde l\'identifiant', (tester) async {
    final app = await open(tester, [...salary, spent(food, 1500, id: 'zem')]);
    await app.tap(find.byTooltip('Actions').first);
    await app.tapText('Modifier');
    for (var i = 0; i < 3; i++) {
      await app.tap(find.bySemanticsLabel('Effacer un chiffre'));
    }
    await app.type('000');
    await app.tapText('Alimentation');
    final m = (await app.load()).journal.movements.last;
    expect((m.id, m.amount), ('zem', 1000));
  });

  testWidgets('supprimer un revenu dépensé signale le manque', (tester) async {
    final app = await open(tester, [...salary, spent(food, 700)]);
    await app.tap(find.byTooltip('Actions').last);
    await app.tapText('Supprimer');
    expect(find.text('Il manque 700${nb}F dans Alimentation'), findsOneWidget);
    await app.tapText('Plus tard');
    await app.tapText('Annuler');
    expect((await app.load()).journal.balance(food.pocket), 4300);
  });

  testWidgets('5 000 mouvements : seules les lignes visibles existent', (
    tester,
  ) async {
    await open(tester, [
      for (var i = 0; i < 5000; i++) spent(food, 100 + i, id: 'x$i'),
    ]);
    expect(find.byTooltip('Actions').evaluate().length, lessThan(30));
  });

  testWidgets('texte à 200 %', (tester) async {
    await open(tester, [
      ...salary,
      spent(food, 999999, note: 'une note assez longue pour passer à la ligne'),
    ], textScale: 2);
    expect(find.text('Alimentation'), findsOneWidget);
  });

  testWidgets('annuler rend le revenu et défait la couverture', (tester) async {
    final app = await open(tester, [
      movement(MovementKind.opening, 9000, to: Pocket.unallocated),
      ...salary,
      spent(food, 700),
    ]);
    await app.tap(find.byTooltip('Actions').last);
    await app.tapText('Supprimer');
    await app.tapText('Prendre 700${nb}F');
    await app.tapText('Annuler');
    final j = (await app.load()).journal;
    expect(j.balance(food.pocket), 4300);
    expect(j.balance(Pocket.unallocated), 10000);
  });
}
