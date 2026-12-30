import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/features/reserves/reserve_view.dart';

import '../../support.dart';

const nb = '\u202F';

Reserve school({Day? due, Repeat repeat = Repeat.none, int target = 90000}) =>
    Reserve(
      id: 'school',
      name: 'Rentrée',
      target: target,
      due: due ?? Day(2027, 9, 15),
      repeat: repeat,
    );

void main() {
  final fun = envelope('fun', name: 'Loisirs');

  Future<TestApp> open(
    WidgetTester tester, {
    Reserve? reserve,
    int saved = 0,
    int unallocated = 0,
    double textScale = 1,
  }) async {
    final app = await pumpApp(
      tester,
      textScale: textScale,
      size: textScale > 1 ? const Size(360, 640) : const Size(360, 900),
      snapshot: BudgetSnapshot(
        envelopes: [fun],
        reserves: [?reserve],
        journal: journalWith(
          unallocated: unallocated,
          held: {if (reserve != null && saved > 0) reserve.pocket: saved},
        ),
      ),
    );
    await app.tap(find.byIcon(MilegoIcons.mail));
    return app;
  }

  Future<void> fill(TestApp app, String label, String text) async {
    final field = find.widgetWithText(TextField, label);
    await app.tester.ensureVisible(field);
    await app.tester.enterText(field, text);
    await app.tester.pumpAndSettle();
  }

  test('une ligne complète, prête ou en retard', () {
    ReserveLine line(Reserve r, int saved) => reserveLineOf(
      BudgetSnapshot(
        reserves: [r],
        journal: journalWith(held: {if (saved > 0) r.pocket: saved}),
      ),
      r,
      testDay,
    );
    expect(
      line(school(), 0).summary,
      '0${nb}F sur 90${nb}000${nb}F · 15${nb}000${nb}F par mois',
    );
    expect(line(school(), 90000).summary, 'Prête · 90${nb}000${nb}F');
    final late = line(school(due: testDay.addDays(-1)), 20000);
    expect(late.isPast, isTrue);
    expect(late.due + 20000, 90000);
    expect(late.summary, contains('Échéance passée'));
  });

  testWidgets('créer une réserve, proposée au revenu suivant', (tester) async {
    final app = await open(tester);
    await app.tapText('Nouvelle réserve');
    await fill(app, 'Nom', 'Rentrée');
    await fill(app, 'Montant à prévoir', '90000');
    expect(isEnabled(tester, 'Enregistrer'), isFalse);
    await app.tapText("Choisir l'échéance");
    await app.tap(find.byIcon(Icons.edit_outlined));
    await tester.enterText(find.byType(TextField).last, '15/09/2027');
    await app.tapText('OK');
    expect(find.text('15${nb}000${nb}F par mois'), findsOneWidget);
    await app.tapText('Enregistrer');
    final r = (await app.load()).reserves.single;
    expect((r.name, r.target, r.due), ('Rentrée', 90000, Day(2027, 9, 15)));

    await app.tap(find.byIcon(MilegoIcons.house));
    await app.tapText('Argent reçu');
    await fill(app, 'Montant reçu', '100000');
    await app.tapText('Continuer');
    expect(find.text('15${nb}000'), findsOneWidget);
  });

  testWidgets('payer moins que prévu archive et rend le reste', (tester) async {
    final app = await open(tester, reserve: school(), saved: 90000);
    await app.tapText('Rentrée');
    await app.tapText('Payer');
    await fill(app, 'Prix payé', '80000');
    await app.tapText('Enregistrer le paiement');
    final s = await app.load();
    expect(s.journal.balance(Pocket.unallocated), 10000);
    expect(s.archivedReserves.single.id, 'school');
    expect(find.text('Rentrée'), findsNothing);
    expect(find.text('Nouvelle réserve'), findsOneWidget);
  });

  testWidgets('annuler rend l\'argent et l\'échéance', (tester) async {
    final r = school(due: Day(2027, 5, 31), repeat: Repeat.yearly);
    final app = await open(tester, reserve: r, saved: 90000);
    await app.tapText('Rentrée');
    await app.tapText('Payer');
    await app.tapText('Enregistrer le paiement');
    expect((await app.load()).reserves.single.due, Day(2028, 5, 31));
    await app.tapText('Annuler');
    final s = await app.load();
    expect(s.reserves.single.due, r.due);
    expect(s.journal.balance(r.pocket), 90000);
  });

  group('supprimer un paiement depuis l\'historique', () {
    Future<TestApp> paid(WidgetTester tester) async {
      final r = school(due: Day(2027, 6, 30), repeat: Repeat.quarterly);
      final app = await open(tester, reserve: r, saved: 90000);
      await app.repository.payReserve(
        r,
        amount: 90000,
        on: testDay,
        newId: () => 'pay',
      );
      await app.tap(find.byIcon(MilegoIcons.receiptText));
      await app.tap(find.byTooltip('Actions').first);
      await app.tapText('Supprimer');
      expect(find.text("Remettre l'échéance au 30 juin ?"), findsOneWidget);
      return app;
    }

    testWidgets('Oui, puis annuler', (tester) async {
      final app = await paid(tester);
      await app.tapText('Oui');
      expect((await app.load()).reserves.single.due, Day(2027, 6, 30));
      await app.tapText('Annuler');
      final s = await app.load();
      expect(s.reserves.single.due, Day(2027, 9, 30));
      expect(s.journal.balance(s.reserves.single.pocket), 0);
    });

    testWidgets('Non garde la nouvelle échéance', (tester) async {
      final app = await paid(tester);
      await app.tapText('Non');
      final s = await app.load();
      expect(s.reserves.single.due, Day(2027, 9, 30));
      expect(s.journal.balance(s.reserves.single.pocket), 90000);
    });
  });

  testWidgets('payer plus que la réserve demande de compléter', (tester) async {
    final app = await open(
      tester,
      reserve: school(),
      saved: 90000,
      unallocated: 8000,
    );
    await app.tapText('Rentrée');
    await app.tapText('Payer');
    await fill(app, 'Prix payé', '95000');
    expect(find.text('Il manque 5${nb}000${nb}F'), findsOneWidget);
    expect(isEnabled(tester, 'Enregistrer le paiement'), isFalse);
    await app.tapText('Compléter la réserve');
    await app.tapText('Déplacer');
    await app.tapText('Enregistrer le paiement');
    final s = await app.load();
    expect(s.journal.total, 3000);
    expect(s.reserves, isEmpty);
  });

  testWidgets('supprimer déplace d\'abord l\'argent', (tester) async {
    final app = await open(tester, reserve: school(), saved: 4000);
    await app.tapText('Rentrée');
    await app.tapText('Supprimer');
    await app.tapText('Déplacer 4${nb}000${nb}F');
    await app.tapText('Déplacer');
    final s = await app.load();
    expect(s.reserves, isEmpty);
    expect(s.journal.balance(Pocket.unallocated), 4000);
  });

  testWidgets('modifier sans toucher une échéance passée', (tester) async {
    final app = await open(tester, reserve: school(due: testDay.addDays(-1)));
    await app.tapText('Rentrée');
    await app.tapText('Modifier');
    await fill(app, 'Nom', 'École');
    await app.tapText('Enregistrer');
    final r = (await app.load()).reserves.single;
    expect((r.name, r.due), ('École', testDay.addDays(-1)));
  });

  testWidgets('tout tient à 200 %', (tester) async {
    final app = await open(
      tester,
      reserve: school(repeat: Repeat.yearly),
      saved: 45000,
      textScale: 2,
    );
    await app.tapText('Rentrée');
    await app.tapText('Payer');
    await fill(app, 'Prix payé', '99999999');
    await app.back();
    await app.tapText('Modifier');
    await app.back();
    expect(find.text('Payer'), findsOneWidget);
  });

  testWidgets('tout juste payée, elle ne demande pas 0 F par mois', (
    tester,
  ) async {
    final r = school(due: Day(2027, 5, 31), repeat: Repeat.yearly);
    final s = BudgetSnapshot(
      reserves: [r.next()!],
      journal: Journal([
        movement(
          MovementKind.opening,
          90000,
          to: r.pocket,
          on: Day(2027, 3, 1),
        ),
        movement(MovementKind.expense, 90000, from: r.pocket, on: testDay),
      ]),
    );
    expect(
      reserveLineOf(s, s.reserves.single, testDay).summary,
      '0${nb}F sur 90${nb}000${nb}F · Prochaine part le mois prochain',
    );
  });

  testWidgets('double appui, un seul paiement', (tester) async {
    final r = school(repeat: Repeat.yearly, target: 40000);
    final app = await open(tester, reserve: r, saved: 90000);
    await app.tapText('Rentrée');
    await app.tapText('Payer');
    await tester.tap(find.text('Enregistrer le paiement'));
    await tester.tap(find.text('Enregistrer le paiement'));
    await tester.pumpAndSettle();
    expect((await app.load()).journal.total, 50000);
  });

  test('annuler un ancien paiement ne change pas l\'échéance', () {
    final r = school(due: Day(2027, 6, 30), repeat: Repeat.quarterly);
    final old = movement(MovementKind.expense, 100, from: r.pocket, id: 'old');
    final last = movement(MovementKind.expense, 100, from: r.pocket, id: 'new');
    final s = BudgetSnapshot(
      reserves: [r],
      journal: journalWith(held: {r.pocket: 1000}, then: [old, last]),
    );
    expect(reserveBefore(s, [old]), isNull);
    expect(reserveBefore(s, [last])!.due, Day(2027, 3, 30));
  });
}
