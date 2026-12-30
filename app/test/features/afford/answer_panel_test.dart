import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/art.dart';
import 'package:milego/core/milego_colors.dart';
import 'package:milego/features/afford/afford_view.dart';
import 'package:milego/features/afford/answer_panel.dart';

import '../../support.dart';

const nb = '\u202F';

void main() {
  final fun = envelope('fun', name: 'Loisirs');
  final moto = project(target: 100000);

  BudgetSnapshot budget({Project? following}) => BudgetSnapshot(
    envelopes: [fun],
    projects: [?following],
    journal: journalWith(
      unallocated: 8000,
      held: {fun.pocket: 5000, if (following != null) following.pocket: 60000},
    ),
  );

  Future<void> ask(
    WidgetTester tester,
    BudgetSnapshot s,
    String price, {
    double width = 390,
  }) async {
    final app = await pumpApp(tester, snapshot: s, size: const Size(390, 1100));
    await app.tapText("Je peux me l'offrir ?");
    await app.fill('Prix', price);
    await app.tap(find.widgetWithText(ChoiceChip, 'Loisirs'));
  }

  Color? face(WidgetTester tester) =>
      (tester
                  .widget<AnimatedContainer>(
                    find
                        .descendant(
                          of: find.byType(AnswerPanel),
                          matching: find.byType(AnimatedContainer),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration)
          .color;

  Finder inPanel(Finder finder) =>
      find.descendant(of: find.byType(AnswerPanel), matching: finder);

  /// The sentences of the answer are all there, untouched.
  void expectWords(BudgetSnapshot s, int price) {
    final answer = affordAnswerOf(s, fun, price, testDay);
    for (final words in [answer.title, ...answer.lines]) {
      expect(inPanel(find.text(words)), findsOneWidget);
    }
  }

  testWidgets("oui : menthe, avec l'objet de l'enveloppe", (tester) async {
    final s = budget();
    await ask(tester, s, '4000');
    expect(face(tester), MilegoColors.light.mint);
    expect(inPanel(find.byType(ArtImage)), findsOneWidget);
    expectWords(s, 4000);
  });

  testWidgets('avec un arbitrage : lilas, et le partage du prix', (
    tester,
  ) async {
    final s = budget();
    await ask(tester, s, '9000');
    expect(face(tester), MilegoColors.light.lilac);
    expectWords(s, 9000);
    expect(
      inPanel(find.text('5${nb}000${nb}F viennent de Loisirs.')),
      findsOneWidget,
    );
    expect(inPanel(find.byType(DelayFrieze)), findsNothing);
  });

  testWidgets('le projet recule : mangue, frise et partage', (tester) async {
    final s = budget(following: moto);
    await ask(tester, s, '25000');
    expect(face(tester), MilegoColors.light.mango);
    expectWords(s, 25000);
    final frieze = tester.widget<DelayFrieze>(find.byType(DelayFrieze));
    // 40 000 F at 1 000 F a day.
    expect(frieze.before, '20 mai');
    expect(frieze.after, '1er juin');
    expect(inPanel(find.text('12 jours')), findsOneWidget);
    expect(inPanel(find.text("Aujourd'hui")), findsOneWidget);
  });

  testWidgets('des dates trop longues passent dessous', (tester) async {
    await ask(
      tester,
      budget(following: project(target: 400000)),
      '25000',
      width: 320,
    );
    expect(inPanel(find.textContaining('Avant : ')), findsOneWidget);
    expect(inPanel(find.textContaining('Après : ')), findsOneWidget);
  });

  testWidgets('pas maintenant : gris, avec ce qui manque', (tester) async {
    final s = budget();
    await ask(tester, s, '20000');
    expect(face(tester), MilegoColors.light.sunken);
    expectWords(s, 20000);
    expect(inPanel(find.byType(DelayFrieze)), findsNothing);
  });

  testWidgets('la réponse se lit dès la première image', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(following: moto),
      size: const Size(390, 1100),
    );
    await app.tapText("Je peux me l'offrir ?");
    await app.fill('Prix', '25000');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Loisirs'));
    await tester.pump();
    expect(
      inPanel(find.text('Possible, mais ton projet recule de 12 jours')),
      findsOneWidget,
    );
    expect(inPanel(find.byType(FadeTransition)), findsNothing);
    await tester.pumpAndSettle();
  });
}
