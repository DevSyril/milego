import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/core/motion.dart';
import 'package:milego/core/navigation.dart';
import 'package:milego/features/entry/entry_screen.dart';

import '../support.dart';

/// With « Supprimer les animations », nothing moves and all can be used.
void main() {
  final fun = envelope('fun', name: 'Loisirs');
  final moto = project(target: 100000);
  BudgetSnapshot budget() => BudgetSnapshot(
    envelopes: [fun],
    projects: [moto],
    journal: journalWith(
      unallocated: 20000,
      held: {fun.pocket: 5000, moto.pocket: 60000},
    ),
  );

  Future<TestApp> open(WidgetTester tester, {BudgetSnapshot? s}) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    return pumpApp(tester, snapshot: s, size: const Size(390, 844));
  }

  /// Where [finder] is on each image until everything is still.
  Future<Set<Offset>> path(WidgetTester tester, Finder finder) async {
    final seen = <Offset>{};
    for (var i = 0; i < 30; i++) {
      if (finder.evaluate().isNotEmpty) seen.add(tester.getTopLeft(finder));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    return seen;
  }

  testWidgets('les écrans apparaissent sur place', (tester) async {
    await open(tester, s: budget());
    for (final (button, title) in [
      (find.byTooltip('Nouvelle dépense'), find.text('Dépense')),
      (find.text("Je peux me l'offrir ?"), find.text('Prix')),
      (find.byTooltip('Réglages'), find.text('Réglages')),
    ]) {
      await tester.tap(button);
      await tester.pump();
      expect(await path(tester, title), hasLength(1));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('bienvenue et démarrage, sans mouvement', (tester) async {
    final app = await open(tester);
    await tester.tap(find.text('Créer mon budget'));
    await tester.pump();
    expect(await path(tester, find.text('Argent disponible')), hasLength(1));
    await app.fill('Argent disponible', '50000');
    await tester.tap(find.text('Continuer'));
    await tester.pump();
    expect(await path(tester, find.text('Où va ton argent ?')), hasLength(1));
    await app.tapText('Loisirs');
    await app.tapText('Continuer');
    await app.tapText('Plus tard');
    await app.tapText('Commencer');
    expect(find.text('Loisirs'), findsOneWidget);
  });

  testWidgets('la réponse, la dépense et la cotisation restent utilisables', (
    tester,
  ) async {
    final app = await open(tester, s: budget());
    await app.tapText("Je peux me l'offrir ?");
    await app.fill('Prix', '45000');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Loisirs'));
    await tester.pump();
    final title = find.textContaining('Possible, mais');
    expect(await path(tester, title), hasLength(1));
    await app.back();

    await app.tap(find.byTooltip('Nouvelle dépense'));
    await app.type('500');
    await app.tap(find.widgetWithText(FilledButton, 'Loisirs'));
    expect(find.text('Annuler'), findsOneWidget);

    await app.tap(find.byIcon(MilegoIcons.flag));
    await app.tapText('Cotiser');
    await app.fill('Montant', '5000');
    await app.tapText('Déplacer');
    expect((await app.load()).journal.balance(moto.pocket), 65000);
  });

  testWidgets('avec les animations, un formulaire monte du bas', (
    tester,
  ) async {
    await pumpApp(tester, snapshot: budget(), size: const Size(390, 844));
    await tester.tap(find.byTooltip('Nouvelle dépense'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final from = tester.getTopLeft(find.text('Dépense')).dy;
    await tester.pumpAndSettle();
    expect(from, greaterThan(tester.getTopLeft(find.text('Dépense')).dy + 100));
    expect(
      ModalRoute.of(tester.element(find.byType(EntryScreen))),
      isA<MilegoRoute<dynamic>>().having(
        (r) => r.transitionDuration,
        'duration',
        Motion.rise,
      ),
    );
  });
}
