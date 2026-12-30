import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/masking.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/core/money.dart';

import '../support.dart';

void main() {
  test('chaque montant disparaît, le reste demeure', () {
    expect(
      maskAmounts(
        'Il manque ${formatFrancs(15000)}, ${formatFrancs(800)}/jour '
        "jusqu'au 30 avril",
      ),
      "Il manque •••, •••/jour jusqu'au 30 avril",
    );
    expect(maskAmounts(formatFrancs(-1234567)), '•••');
  });

  final amount = RegExp('\\d\u202FF');

  List<String> spoken(WidgetTester tester) {
    final labels = <String>[];
    void visit(SemanticsNode node) {
      labels.add('${node.label} ${node.value} ${node.hint} ${node.tooltip}');
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(find.byType(Navigator)));
    return labels;
  }

  Iterable<String> written(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .map((t) => t.text.toPlainText());

  final food = envelope('food', name: 'Alimentation', essential: true);
  final fun = envelope('fun', name: 'Loisirs', position: 1);
  final week = Period(Day(2027, 3, 29), Day(2027, 4, 4));

  BudgetSnapshot budget({bool withChallenge = true}) => BudgetSnapshot(
    envelopes: [food, fun],
    projects: [project()],
    journal: journalWith(
      unallocated: 8000,
      held: {
        food.pocket: 1000,
        fun.pocket: 42000,
        const Pocket.project('moto'): 60000,
      },
      then: [
        movement(
          MovementKind.expense,
          3000,
          from: food.pocket,
          on: Day(2027, 4, 2),
        ),
      ],
    ),
    challenges: [
      if (withChallenge)
        StoredChallenge(
          Challenge(
            envelopeId: 'fun',
            week: week,
            reference: 10000,
            target: 8000,
          ),
          ChallengeState.active,
        ),
    ],
    reserves: [
      Reserve(id: 'r', name: 'Rentrée', target: 90000, due: Day(2027, 4, 30)),
    ],
    postponed: [
      PostponedPurchase(
        id: 'p',
        name: 'Casque',
        price: 12000,
        envelopeId: 'fun',
        remindOn: Day(2027, 4, 9),
      ),
    ],
  );

  for (final (day, challenge) in [(testDay, true), (Day(2027, 4, 27), false)]) {
    testWidgets('accueil masqué le $day', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await pumpApp(
        tester,
        snapshot: budget(withChallenge: challenge),
        today: day,
        size: const Size(360, 2000),
      );
      expect(written(tester).where(amount.hasMatch), isNotEmpty);
      await app.tap(find.byTooltip('Masquer les montants'));
      expect(written(tester).where(amount.hasMatch), isEmpty);
      expect(spoken(tester).where(amount.hasMatch), isEmpty);
      expect(
        spoken(tester).where((l) => l.contains('montant masqué')),
        isNotEmpty,
      );
      expect(find.byTooltip('Afficher les montants'), findsOneWidget);
      expect((await app.load()).settings.hidesAmounts, isTrue);

      // The other tabs still show them.
      await app.tap(find.byIcon(MilegoIcons.receiptText));
      expect(written(tester).where(amount.hasMatch), isNotEmpty);
      semantics.dispose();
    });
  }

  testWidgets('le message après une dépense est masqué aussi', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget().withSettings(const BudgetSettings(hidesAmounts: true)),
      size: const Size(360, 2000),
    );
    await app.tap(find.byTooltip('Nouvelle dépense'));
    await app.type('500');
    await app.tapText('Loisirs');
    expect(find.text('Annuler'), findsOneWidget);
    expect(written(tester).where(amount.hasMatch), isEmpty);
  });

  testWidgets('masqué à 200 %', (tester) async {
    await pumpApp(
      tester,
      snapshot: budget().withSettings(const BudgetSettings(hidesAmounts: true)),
      textScale: 2,
    );
  });
}
