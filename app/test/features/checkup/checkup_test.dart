import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/features/checkup/checkup_view.dart';

import '../../support.dart';

const nb = '\u202F';

final fun = envelope('fun', name: 'Loisirs');

void main() {
  BudgetSnapshot budget({
    int unallocated = 8000,
    int held = 42000,
    Day? reconciledOn,
    Project? project,
    int saved = 0,
  }) => BudgetSnapshot(
    envelopes: [fun],
    projects: [?project],
    journal: journalWith(
      unallocated: unallocated,
      held: {fun.pocket: held, if (saved > 0) project!.pocket: saved},
    ),
    settings: BudgetSettings(reconciledOn: reconciledOn),
  );

  test('proposé 7 jours après le début ou le dernier point', () {
    expect(isCheckupDue(budget(), Day(2027, 4, 7)), isFalse);
    expect(isCheckupDue(budget(), Day(2027, 4, 8)), isTrue);
    final s = budget(reconciledOn: Day(2027, 4, 8));
    expect(isCheckupDue(s, Day(2027, 4, 14)), isFalse);
    expect(isCheckupDue(s, Day(2027, 4, 15)), isTrue);
  });

  Future<TestApp> open(
    WidgetTester tester,
    BudgetSnapshot s, {
    required String actual,
    double textScale = 1,
  }) async {
    final app = await pumpApp(
      tester,
      snapshot: s,
      textScale: textScale,
      size: textScale > 1 ? const Size(360, 640) : const Size(360, 1000),
    );
    await app.tapText('Compter');
    expect(find.textContaining('50${nb}000'), findsNothing);
    expect(isEnabled(tester, 'Continuer'), isFalse);
    await tester.enterText(
      find.widgetWithText(TextField, 'Argent que tu as vraiment'),
      actual,
    );
    await tester.pumpAndSettle();
    await app.tapText('Continuer');
    return app;
  }

  testWidgets('exemple du PRD', (tester) async {
    final app = await open(tester, budget(), actual: '45000');
    expect(find.text('5${nb}000${nb}F de dépenses non notées'), findsOneWidget);
    await app.tapText('Confirmer');
    var s = await app.load();
    expect(s.journal.balance(Pocket.unallocated), 3000);
    expect(s.journal.total, 45000);
    expect(s.settings.reconciledOn, testDay);
    expect(find.text('Compter'), findsNothing);
    await app.tapText('Annuler');
    s = await app.load();
    expect(s.journal.balance(Pocket.unallocated), 8000);
  });

  testWidgets('argent retrouvé, nommé dans l\'historique', (tester) async {
    final app = await open(tester, budget(), actual: '53000');
    expect(find.text('3${nb}000${nb}F retrouvés'), findsOneWidget);
    await app.tapText('Confirmer');
    final s = await app.load();
    expect(s.journal.balance(Pocket.unallocated), 11000);
    expect(s.journal.balance(fun.pocket), 42000);
    await app.tap(find.byIcon(MilegoIcons.receiptText));
    expect(find.text('Argent retrouvé'), findsOneWidget);
  });

  testWidgets('le reste vient d\'une autre poche', (tester) async {
    final app = await open(tester, budget(), actual: '40000');
    expect(
      find.text('Il manque encore 2${nb}000${nb}F. Où les prendre ?'),
      findsOneWidget,
    );
    expect(isEnabled(tester, 'Confirmer'), isFalse);
    await tester.enterText(find.widgetWithText(TextField, 'Loisirs'), '2000');
    await tester.pumpAndSettle();
    await app.tapText('Confirmer');
    final j = (await app.load()).journal;
    expect(j.balance(Pocket.unallocated), 0);
    expect(j.balance(fun.pocket), 40000);
    await app.tap(find.byIcon(MilegoIcons.receiptText));
    expect(find.text('Dépenses non notées'), findsOneWidget);
  });

  testWidgets('couvrir plus tard', (tester) async {
    final app = await open(tester, budget(), actual: '40000');
    await app.tapText('Couvrir plus tard');
    expect((await app.load()).journal.balance(Pocket.unallocated), -2000);
    expect(
      find.text('Ton prochain revenu comblera ce manque.'),
      findsOneWidget,
    );
  });

  testWidgets('choisir une autre poche dès le départ', (tester) async {
    final p = project();
    final app = await open(
      tester,
      budget(project: p, saved: 30000, held: 12000),
      actual: '45000',
    );
    await app.tapText('Prendre ailleurs');
    await tester.enterText(find.widgetWithText(TextField, 'Moto'), '3000');
    await tester.pumpAndSettle();
    expect(find.text('Ton projet recule de 3 jours'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Moto'), '6000');
    await tester.pumpAndSettle();
    expect(find.text('1${nb}000${nb}F en trop'), findsOneWidget);
    expect(isEnabled(tester, 'Confirmer'), isFalse);
    await tester.enterText(find.widgetWithText(TextField, 'Moto'), '3000');
    await tester.pumpAndSettle();
    await app.tapText('Confirmer');
    final j = (await app.load()).journal;
    expect(j.balance(p.pocket), 27000);
    expect(j.balance(Pocket.unallocated), 6000);
  });

  testWidgets('tout est juste', (tester) async {
    final app = await open(tester, budget(), actual: '50000');
    expect(find.text('Tout est juste'), findsOneWidget);
    final before = (await app.load()).journal.movements.length;
    await app.tapText('Terminer');
    final s = await app.load();
    expect(s.journal.movements, hasLength(before));
    expect(s.settings.reconciledOn, testDay);
  });

  testWidgets('zéro franc est une réponse', (tester) async {
    final app = await open(
      tester,
      budget(held: 0, unallocated: 700),
      actual: '0',
    );
    await app.tapText('Confirmer');
    expect((await app.load()).journal.total, 0);
  });

  testWidgets('demain, ou depuis les réglages', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(),
      size: const Size(360, 1000),
    );
    await app.tapText('Demain');
    expect(find.text('Compter'), findsNothing);
    await app.tap(find.byTooltip('Réglages'));
    await app.tapText('Faire le point');
    expect(find.text('Continuer'), findsOneWidget);
    await app.back();
    await app.back();
    await app.goTo(testDay.addDays(1));
    expect(find.text('Compter'), findsOneWidget);
  });

  testWidgets('tout tient à 200 %', (tester) async {
    final app = await open(
      tester,
      budget(project: project(), saved: 100),
      actual: '100',
      textScale: 2,
    );
    await app.tapText('Couvrir plus tard');
    expect((await app.load()).journal.total, 100);
  });

  testWidgets('budget changé avant de confirmer : nouvel écart', (
    tester,
  ) async {
    final app = await open(tester, budget(), actual: '45000');
    await app.repository.record([
      movement(MovementKind.expense, 1000, from: fun.pocket, on: testDay),
    ]);
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();
    expect((await app.load()).journal.total, 49000);
    expect(find.textContaining('a changé'), findsOneWidget);
    expect(find.text('4${nb}000${nb}F de dépenses non notées'), findsOneWidget);
    await app.tapText('Confirmer');
    expect((await app.load()).journal.total, 45000);
  });

  testWidgets('la fin du mois vide une enveloppe choisie', (tester) async {
    final swept = envelope(
      'fun',
      name: 'Loisirs',
      leftover: Leftover.toUnallocated,
    );
    final app = await pumpApp(
      tester,
      today: Day(2027, 4, 30),
      size: const Size(360, 1000),
      snapshot: BudgetSnapshot(
        envelopes: [swept],
        journal: journalWith(held: {swept.pocket: 9000}),
        settings: BudgetSettings(closedThrough: Day(2027, 4, 29)),
      ),
    );
    await app.tapText('Compter');
    await tester.enterText(
      find.widgetWithText(TextField, 'Argent que tu as vraiment'),
      '7000',
    );
    await tester.pumpAndSettle();
    await app.tapText('Continuer');
    await tester.enterText(find.widgetWithText(TextField, 'Loisirs'), '2000');
    await tester.pumpAndSettle();
    await app.goTo(Day(2027, 5, 1));
    await app.tapText('Confirmer');
    expect(tester.takeException(), isNull);
    expect(find.textContaining('a changé'), findsOneWidget);
    await app.tapText('Confirmer');
    expect((await app.load()).journal.balance(Pocket.unallocated), 7000);
  });

  test('l\'argent du mois suivant ne se prend pas', () {
    final s = BudgetSnapshot(
      envelopes: [fun],
      journal: journalWith(
        unallocated: 5000,
        then: [
          Movement(
            id: 'early',
            kind: MovementKind.allocation,
            date: Day(2027, 4, 28),
            fundsFrom: Day(2027, 5, 1),
            amount: 4000,
            from: Pocket.unallocated,
            to: fun.pocket,
          ),
        ],
      ),
    );
    final draft = CheckupDraft.of(s, 1000, Day(2027, 4, 29));
    expect(draft.available, isEmpty);
  });

  testWidgets('double appui, un seul écart', (tester) async {
    final app = await open(tester, budget(), actual: '45000');
    await tester.tap(find.text('Confirmer'));
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();
    expect((await app.load()).journal.total, 45000);
  });
}
