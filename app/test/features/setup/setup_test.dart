import 'package:budget_engine/budget_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:milego/core/amount_field.dart';
import 'package:milego/core/money.dart';
import 'package:milego/features/home/home_screen.dart';

import '../../support.dart';

void main() {
  Future<void> fill(TestApp app, String label, String text) async {
    final field = find.widgetWithText(AmountField, label);
    await app.tester.ensureVisible(field);
    await app.tester.enterText(field, text);
    await app.tester.pumpAndSettle();
  }

  Future<TestApp> toStep2(WidgetTester tester, String available) async {
    final app = await pumpApp(tester);
    await app.begin();
    await fill(app, 'Argent disponible', available);
    await app.tapText('Continuer');
    return app;
  }

  Future<void> choose(TestApp app, String name, [String? monthly]) async {
    await app.tapText(name);
    if (monthly != null) {
      await fill(app, '$name, par mois (facultatif)', monthly);
    }
  }

  testWidgets('parcours complet', (tester) async {
    final app = await toStep2(tester, '100000');
    await choose(app, 'Alimentation', '30000');
    await choose(app, 'Loyer', '40000');
    await app.tapText('Continuer');
    await tester.enterText(
      find.widgetWithText(TextField, 'Ton projet'),
      'Moto',
    );
    await fill(app, 'Montant à réunir', '500000');
    await app.pickDeadline();
    await fill(app, 'Cotisation par mois', '20000');
    await app.tapText('Continuer');
    expect(find.text('Voici ta répartition'), findsOneWidget);
    expect(find.text(formatFrancs(10000)), findsOneWidget);
    await app.tapText('Commencer');

    expect(find.byType(HomeScreen), findsOneWidget);
    final s = await app.load();
    expect(s.journal.balance(Pocket.unallocated), 10000);
    expect(s.mainProject!.deadline, isNotNull);
    expect(s.journal.balance(s.mainProject!.pocket), 20000);
    final rent = s.envelopes.singleWhere((e) => e.name == 'Loyer');
    expect(rent.type, EnvelopeType.singlePayment);
    expect(rent.essential, isTrue);
    expect(s.journal.balance(rent.pocket), 40000);
  });

  testWidgets('argent insuffisant et projet remis à plus tard', (tester) async {
    final app = await toStep2(tester, '50000');
    await choose(app, 'Alimentation', '30000');
    await choose(app, 'Loyer', '40000');
    await app.tapText('Continuer');
    await app.tapText('Plus tard');
    await app.tapText('Commencer');
    final s = await app.load();
    expect(s.projects, isEmpty);
    expect(
      {for (final e in s.envelopes) e.name: s.journal.balance(e.pocket)},
      {'Loyer': 40000, 'Alimentation': 10000},
    );
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('zéro franc et une enveloppe personnalisée', (tester) async {
    final app = await toStep2(tester, '0');
    await app.tapText('Autre enveloppe');
    await tester.enterText(find.widgetWithText(TextField, 'Nom'), 'Cadeaux');
    await tester.pumpAndSettle();
    await app.tapText('Ajouter');
    await app.tapText('Continuer');
    await app.tapText('Plus tard');
    await app.tapText('Commencer');
    final s = await app.load();
    expect(s.envelopes.single.name, 'Cadeaux');
    expect(s.journal.movements, isEmpty);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('une enveloppe est nécessaire, le retour garde les choix', (
    tester,
  ) async {
    final app = await toStep2(tester, '70000');
    expect(isEnabled(tester, 'Continuer'), isFalse);
    await choose(app, 'Transport', '15000');
    expect(isEnabled(tester, 'Continuer'), isTrue);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('70\u202F000'), findsOneWidget);
    await app.tapText('Continuer');
    expect(find.text('15\u202F000'), findsOneWidget);
  });

  testWidgets('texte à 200 %', (tester) async {
    final app = await pumpApp(tester, textScale: 2);
    await app.begin();
    await fill(app, 'Argent disponible', '100000');
    await app.tapText('Continuer');
    await choose(app, 'Communication', '999999');
    await app.tapText('Continuer');
    await app.tapText('Plus tard');
    await app.tapText('Commencer');
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
