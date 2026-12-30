import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show DatePickerDialog, Size, TextField;
import 'package:milego/features/entry/entry_order.dart';
import 'package:milego/features/entry/entry_screen.dart';
import 'package:milego/features/entry/overspend.dart';

import '../../support.dart';

final food = envelope('food', name: 'Alimentation', essential: true);
final taxi = envelope('taxi', name: 'Transport', position: 1);
final fun = envelope('fun', name: 'Loisirs', position: 2);

Movement spent(Envelope e, int amount, Day on) =>
    movement(MovementKind.expense, amount, from: e.pocket, on: on);

BudgetSnapshot budget({
  int unallocated = 0,
  Map<Pocket, int>? held,
  List<Movement> then = const [],
  Project? project,
}) => BudgetSnapshot(
  envelopes: [food, taxi, fun],
  projects: [?project],
  journal: journalWith(
    unallocated: unallocated,
    held: held ?? {food.pocket: 30000, taxi.pocket: 15000, fun.pocket: 3000},
    then: then,
  ),
);

void main() {
  test('les enveloppes les plus utilisées viennent en premier', () {
    final s = budget(
      then: [
        for (var i = 0; i < 5; i++) spent(taxi, 100, Day(2027, 4, 2 + i)),
        for (var i = 0; i < 2; i++) spent(food, 100, Day(2027, 4, 2)),
        for (var i = 0; i < 9; i++) spent(fun, 1, testDay.addDays(-31)),
      ],
    );
    expect(envelopesByUse(s, testDay).map((e) => e.id), [
      'taxi',
      'food',
      'fun',
    ]);
  });

  test('les sources couvrent au plus le manque', () {
    final s = budget(
      unallocated: 500,
      then: [spent(fun, 5000, testDay)],
      project: project(),
    );
    final sources = coverSources(s, fun, testDay);
    expect(
      [for (final c in sources) (c.name, c.amount)],
      [('À répartir', 500), ('Alimentation', 2000), ('Transport', 2000)],
    );
  });

  Future<void> openEntry(TestApp app) =>
      app.tap(find.byTooltip('Nouvelle dépense'));

  testWidgets('une dépense en deux gestes, puis annulée', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    await openEntry(app);
    expect(isEnabled(tester, 'Transport'), isFalse);
    await app.type('1500');
    await app.tapText('Transport');
    final m = (await app.load()).journal.movements.last;
    expect((m.kind, m.amount, m.date), (MovementKind.expense, 1500, testDay));
    expect(m.from, taxi.pocket);
    expect(find.byType(EntryScreen), findsNothing);
    expect(
      find.text('Transport : 600\u202FF par jour jusqu\'au 30.'),
      findsOneWidget,
    );
    await app.tapText('Annuler');
    expect((await app.load()).journal.balance(taxi.pocket), 15000);
  });

  testWidgets('deux appuis rapides, une seule dépense', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    await openEntry(app);
    await app.type('1500');
    await tester.tap(find.text('Transport'));
    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    expect((await app.load()).journal.balance(taxi.pocket), 13500);
  });

  testWidgets('note et date de la veille', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    await openEntry(app);
    await app.type('700');
    await app.tapText('Détails');
    await app.tapText('Hier');
    await tester.enterText(find.widgetWithText(TextField, 'Note'), 'zem');
    await tester.pumpAndSettle();
    await app.tapText('Transport');
    final m = (await app.load()).journal.movements.last;
    expect((m.note, m.date), ('zem', testDay.addDays(-1)));
  });

  testWidgets('un dépassement se couvre avec plusieurs poches', (tester) async {
    final app = await pumpApp(tester, snapshot: budget(unallocated: 500));
    await openEntry(app);
    await app.type('5000');
    await app.tapText('Loisirs');
    expect(
      find.text('Il manque 2\u202F000\u202FF dans Loisirs'),
      findsOneWidget,
    );
    await app.tapText('Prendre 500\u202FF');
    expect(
      find.text('Il manque 1\u202F500\u202FF dans Loisirs'),
      findsOneWidget,
    );
    await app.tap(find.text('Prendre 1\u202F500\u202FF').last);
    expect(find.textContaining('Il manque'), findsNothing);
    final j = (await app.load()).journal;
    expect(j.balance(Pocket.unallocated), 0);
    expect(j.balance(taxi.pocket), 13500);
    expect(j.balance(fun.pocket), 0);
  });

  testWidgets('le retard du projet est annoncé avant', (tester) async {
    final p = project();
    final app = await pumpApp(
      tester,
      snapshot: budget(project: p, held: {fun.pocket: 3000, p.pocket: 60000}),
    );
    await openEntry(app);
    await app.type('5000');
    await app.tapText('Loisirs');
    expect(find.textContaining('recule de 2 jours'), findsOneWidget);
    await app.tapText('Plus tard');
    expect((await app.load()).journal.balance(fun.pocket), -2000);
    expect(find.text('il manque 2\u202F000\u202FF'), findsOneWidget);
  });

  testWidgets('texte à 200 %', (tester) async {
    final app = await pumpApp(tester, snapshot: budget(), textScale: 2);
    await openEntry(app);
    await app.type('9999');
    await app.tapText('Détails');
    await app.tapText('Loisirs');
    expect(find.text("D'où vient cet argent ?"), findsOneWidget);
    await app.tapText('Plus tard');
  });

  group('annuler défait aussi la couverture', () {
    testWidgets('partielle', (tester) async {
      final app = await pumpApp(tester, snapshot: budget(unallocated: 500));
      await openEntry(app);
      await app.type('5000');
      await app.tapText('Loisirs');
      await app.tapText('Prendre 500\u202FF');
      await app.tapText('Plus tard');
      await app.tapText('Annuler');
      final j = (await app.load()).journal;
      expect(j.balance(fun.pocket), 3000);
      expect(j.balance(Pocket.unallocated), 500);
    });

    testWidgets('totale', (tester) async {
      final app = await pumpApp(tester, snapshot: budget(unallocated: 9000));
      await openEntry(app);
      await app.type('5000');
      await app.tapText('Loisirs');
      await app.tap(find.text('Prendre 2\u202F000\u202FF').first);
      expect(find.textContaining('Loisirs : il reste 0'), findsOneWidget);
      await app.tapText('Annuler');
      final j = (await app.load()).journal;
      expect(j.balance(fun.pocket), 3000);
      expect(j.balance(Pocket.unallocated), 9000);
    });

    testWidgets('plus tard, depuis l\'accueil : ancien message retiré', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        snapshot: budget(),
        size: const Size(360, 900),
      );
      await openEntry(app);
      await app.type('5000');
      await app.tapText('Loisirs');
      await app.tapText('Plus tard');
      await app.tapText('il manque 2\u202F000\u202FF');
      await app.tap(find.text('Prendre 2\u202F000\u202FF').first);
      expect(find.text('Annuler'), findsNothing);
    });
  });

  testWidgets('deux dépenses de suite à 200 %', (tester) async {
    final app = await pumpApp(tester, snapshot: budget(), textScale: 2);
    await openEntry(app);
    await app.type('100');
    await app.tapText('Alimentation');
    expect(find.text('Annuler'), findsOneWidget);
    await openEntry(app);
    expect(find.text('Annuler'), findsNothing);
    await app.type('200');
    await app.tapText('Alimentation');
    expect((await app.load()).journal.balance(food.pocket), 29700);
  });

  testWidgets('un échec est dit, sans fermer l\'écran', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    await app.failWrites();
    await openEntry(app);
    await app.type('100');
    await app.tapText('Transport');
    expect(find.textContaining("Ce n'est pas enregistré"), findsOneWidget);
    expect(find.byType(EntryScreen), findsOneWidget);
  });

  testWidgets('une dépense ne peut pas précéder le budget', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    await openEntry(app);
    await app.tapText('Détails');
    await app.tapText('Autre date');
    final picker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(picker.firstDate, DateTime(2027, 4));
  });

  testWidgets('pas de veille le premier jour', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(),
      today: Day(2027, 4, 1),
    );
    await openEntry(app);
    await app.tapText('Détails');
    expect(find.text("Aujourd'hui"), findsOneWidget);
    expect(find.text('Hier'), findsNothing);
  });

  testWidgets('prendre à une enveloppe hebdomadaire prévient', (tester) async {
    final weekly = envelope(
      'taxi',
      name: 'Transport',
      position: 1,
      period: EnvelopePeriod.week,
      funding: FixedFunding(10000),
    );
    final app = await pumpApp(
      tester,
      snapshot: BudgetSnapshot(
        envelopes: [weekly, fun],
        journal: journalWith(
          held: {weekly.pocket: 40000},
          then: [spent(fun, 2000, testDay)],
        ),
      ),
    );
    await app.tapText('il manque 2\u202F000\u202FF');
    expect(find.text('Les semaines suivantes seront réduites'), findsOneWidget);
  });

  testWidgets('dépense oubliée du mois dernier', (tester) async {
    final swept = envelope(
      'fun',
      name: 'Loisirs',
      leftover: Leftover.toUnallocated,
    );
    final app = await pumpApp(
      tester,
      today: Day(2027, 5, 1),
      size: const Size(360, 1000),
      snapshot: BudgetSnapshot(
        envelopes: [swept],
        journal: journalWith(held: {swept.pocket: 5000}),
        settings: BudgetSettings(closedThrough: Day(2027, 4, 29)),
      ),
    );
    expect((await app.load()).journal.balance(Pocket.unallocated), 5000);
    await openEntry(app);
    await app.type('3000');
    await app.tapText('Détails');
    await app.tapText('Hier');
    await app.tapText('Loisirs');
    expect(find.textContaining("D'où vient"), findsNothing);
    expect(
      find.textContaining('3\u202F000\u202FF sont revenus de À répartir.'),
      findsOneWidget,
    );
    var j = (await app.load()).journal;
    expect(j.balance(swept.pocket), 0);
    expect(j.balance(Pocket.unallocated), 2000);
    await app.tapText('Annuler');
    j = (await app.load()).journal;
    expect(j.balance(swept.pocket), 0);
    expect(j.balance(Pocket.unallocated), 5000);
  });
}
