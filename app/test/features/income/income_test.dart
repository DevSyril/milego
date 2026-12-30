import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size, TextField;
import 'package:milego/features/income/income_draft.dart';

import '../../support.dart';

const nb = '\u202F';

void main() {
  final rent = envelope(
    'rent',
    name: 'Loyer',
    type: EnvelopeType.singlePayment,
    funding: FixedFunding(40000),
  );
  final food = envelope(
    'food',
    name: 'Alimentation',
    position: 1,
    funding: PercentFunding(50),
  );
  final moto = Project(
    id: 'moto',
    name: 'Moto',
    target: 500000,
    plannedMonthly: 0,
    createdOn: Day(2027, 3, 10),
    funding: PercentFunding(20),
  );
  BudgetSnapshot budget([List<Movement> then = const []]) => BudgetSnapshot(
    envelopes: [rent, food],
    projects: [moto],
    journal: Journal(then),
  );

  test('proposition, modification et excès', () {
    var d = IncomeDraft.propose(budget(), income: 150000, today: testDay);
    expect(d.amounts, {
      rent.pocket: 40000,
      food.pocket: 55000,
      moto.pocket: 22000,
    });
    expect(d.unallocatedAfter, 33000);
    d = d.withAmount(rent.pocket, 50000);
    expect(d.amounts[food.pocket], 55000);
    expect(d.unallocatedAfter, 23000);
    expect(d.excess, 0);
    d = d.withAmount(food.pocket, 79000);
    expect(d.excess, 1000);
  });

  test('le manque de « À répartir » est comblé d\'abord', () {
    final s = budget([
      movement(MovementKind.adjustment, 3000, from: Pocket.unallocated),
    ]);
    final d = IncomeDraft.propose(s, income: 10000, today: testDay);
    expect(d.amounts[rent.pocket], 7000);
    expect(d.unallocatedAfter, 0);
  });

  Future<void> receive(TestApp app, String amount) async {
    await app.tapText('Argent reçu');
    await app.tester.enterText(
      find.widgetWithText(TextField, 'Montant reçu'),
      amount,
    );
    await app.tester.pumpAndSettle();
    await app.tapText('Continuer');
  }

  testWidgets('confirmer une fois, puis annuler', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    await receive(app, '150000');
    expect(find.textContaining('quel mois'), findsNothing);
    await tester.tap(find.text('Confirmer'));
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();
    final j = (await app.load()).journal;
    expect(j.total, 150000);
    expect(j.balance(rent.pocket), 40000);
    await app.tapText('Annuler');
    expect((await app.load()).journal.movements, isEmpty);
  });

  testWidgets('un excès bloque la confirmation', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    await receive(app, '40000');
    await tester.enterText(find.widgetWithText(TextField, 'Loyer'), '41000');
    await tester.pumpAndSettle();
    expect(find.text('1${nb}000${nb}F en trop'), findsOneWidget);
    expect(isEnabled(tester, 'Confirmer'), isFalse);
  });

  testWidgets('un salaire en avance pour le mois suivant', (tester) async {
    final app = await pumpApp(
      tester,
      today: Day(2027, 4, 29),
      snapshot: budget([
        movement(MovementKind.opening, 40000, to: Pocket.unallocated),
        movement(
          MovementKind.allocation,
          40000,
          from: Pocket.unallocated,
          to: rent.pocket,
        ),
      ]),
    );
    await receive(app, '150000');
    expect(find.text('Cet argent est pour quel mois ?'), findsOneWidget);
    await app.tapText('mai');
    await app.tapText('Confirmer');
    final j = (await app.load()).journal;
    expect(j.balance(rent.pocket), 80000);
    expect(j.movements.last.fundsFrom, Day(2027, 5, 1));
  });

  testWidgets('texte à 200 %', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(),
      today: Day(2027, 4, 29),
      textScale: 2,
    );
    await receive(app, '150000');
    await app.tapText('Confirmer');
    expect((await app.load()).journal.total, 150000);
  });

  testWidgets('un petit revenu réduit un grand manque', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget([
        movement(MovementKind.adjustment, 10000, from: Pocket.unallocated),
      ]),
    );
    await receive(app, '6000');
    expect(find.textContaining('en trop'), findsNothing);
    await app.tapText('Confirmer');
    expect((await app.load()).journal.balance(Pocket.unallocated), -4000);
  });

  test('partager plus que rien reste un excès', () {
    final s = budget([
      movement(MovementKind.adjustment, 10000, from: Pocket.unallocated),
    ]);
    final d = IncomeDraft.propose(s, income: 6000, today: testDay);
    expect(d.withAmount(rent.pocket, 500).excess, 500);
  });

  testWidgets('la source est gardée, proposée ensuite, et se retire', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(),
      size: const Size(360, 900),
    );
    Future<List<(MovementKind, String?)>> notes() async => [
      for (final m in (await app.load()).journal.movements) (m.kind, m.note),
    ];
    await app.tapText('Argent reçu');
    await app.tapText('Salaire');
    await app.back();
    await receive(app, '1000');
    await app.tapText('Confirmer');
    expect((await notes()).first, (MovementKind.income, null));

    await app.tapText('Argent reçu');
    await app.tapText('Vente');
    await app.fill('Montant reçu', '1000');
    await app.tapText('Continuer');
    await app.tapText('Confirmer');
    expect((await notes()).where((n) => n.$2 != null), [
      (MovementKind.income, 'Vente'),
    ]);

    // Proposed again, then taken away.
    await receive(app, '1000');
    await app.tapText('Confirmer');
    expect((await notes()).where((n) => n.$2 == 'Vente'), hasLength(2));
    await app.tapText('Argent reçu');
    await app.tapText('Vente');
    await app.fill('Montant reçu', '1000');
    await app.tapText('Continuer');
    await app.tapText('Confirmer');
    expect((await notes()).where((n) => n.$2 == 'Vente'), hasLength(2));
  });
}
