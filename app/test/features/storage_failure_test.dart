import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';

import '../support.dart';

/// Each screen says that nothing was saved, and keeps what was typed.
void main() {
  final fun = envelope('fun', name: 'Loisirs');
  final moto = project();
  final school = Reserve(
    id: 'school',
    name: 'Rentrée',
    target: 9000,
    due: Day(2027, 9, 15),
  );

  Future<TestApp> open(WidgetTester tester) => pumpApp(
    tester,
    size: const Size(360, 1200),
    snapshot: BudgetSnapshot(
      envelopes: [fun],
      projects: [moto],
      reserves: [school],
      journal: journalWith(
        unallocated: 8000,
        held: {fun.pocket: 42000, moto.pocket: 60000, school.pocket: 9000},
      ),
    ),
  );

  Future<void> expectFailure(
    TestApp app,
    String action, {
    required String stays,
  }) async {
    final before = (await app.load()).journal.movements.length;
    await app.failWrites();
    await app.tapText(action);
    expect(find.textContaining("Ce n'est pas enregistré"), findsOneWidget);
    expect(find.text(stays), findsWidgets);
    expect(isEnabled(app.tester, action), isTrue);
    expect((await app.load()).journal.movements, hasLength(before));
  }

  Future<void> type(TestApp app, String label, String text) async {
    await app.tester.enterText(find.widgetWithText(TextField, label), text);
    await app.tester.pumpAndSettle();
  }

  testWidgets('achat', (tester) async {
    final app = await open(tester);
    await app.tapText("Je peux me l'offrir ?");
    await type(app, 'Prix', '5000');
    await app.tap(find.widgetWithText(ChoiceChip, 'Loisirs'));
    await expectFailure(app, "Enregistrer l'achat", stays: 'Oui');
  });

  testWidgets('achat remis à plus tard', (tester) async {
    final app = await open(tester);
    await app.tapText("Je peux me l'offrir ?");
    await type(app, 'Prix', '5000');
    await app.tap(find.widgetWithText(ChoiceChip, 'Loisirs'));
    await expectFailure(app, 'Y repenser', stays: 'Oui');
  });

  testWidgets('projet', (tester) async {
    final app = await open(tester);
    await app.tap(find.byIcon(MilegoIcons.flag));
    await app.tapText('Ajuster le projet');
    await type(app, 'Ton projet', 'Vélo');
    await expectFailure(app, 'Enregistrer', stays: 'Vélo');
  });

  testWidgets('fin du projet', (tester) async {
    final app = await open(tester);
    await app.tap(find.byIcon(MilegoIcons.flag));
    await app.tapText('Terminer le projet');
    await expectFailure(app, 'Terminer', stays: 'Terminer Moto');
  });

  testWidgets('réserve et paiement', (tester) async {
    final app = await open(tester);
    await app.tap(find.byIcon(MilegoIcons.mail));
    await app.tapText('Rentrée');
    await app.tapText('Payer');
    await expectFailure(app, 'Enregistrer le paiement', stays: 'Payer Rentrée');
  });

  testWidgets('faire le point', (tester) async {
    final app = await open(tester);
    await app.tapText('Compter');
    await type(app, 'Argent que tu as vraiment', '118000');
    await app.tapText('Continuer');
    await expectFailure(app, 'Confirmer', stays: 'Faire le point');
  });
}
