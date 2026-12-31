import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/features/home/home_view.dart';

import '../../support.dart';

final food = envelope('food', name: 'Alimentation');
final rent = envelope(
  'rent',
  name: 'Loyer',
  type: EnvelopeType.singlePayment,
  position: 1,
);
final fun = envelope('fun', name: 'Loisirs', position: 2);
const nb = '\u202F';

BudgetSnapshot budget({
  Map<Pocket, int> held = const {},
  List<Movement> then = const [],
  Project? project,
  int unallocated = 0,
}) => BudgetSnapshot(
  envelopes: [food, rent, fun],
  projects: [?project],
  journal: journalWith(unallocated: unallocated, held: held, then: then),
);

void main() {
  test('état de chaque enveloppe', () {
    final s = budget(
      held: {food.pocket: 30000, rent.pocket: 40000, fun.pocket: 3000},
      then: [
        for (final (e, amount) in [(food, 16000), (fun, 5000)])
          movement(
            MovementKind.expense,
            amount,
            from: e.pocket,
            on: Day(2027, 4, 9),
          ),
      ],
    );
    expect(
      [for (final l in homeViewOf(s, testDay).envelopes) (l.flag, l.available)],
      [
        (EnvelopeFlag.fast, 14000),
        (EnvelopeFlag.none, 40000),
        (EnvelopeFlag.overspent, -2000),
      ],
    );
  });

  test('projet récent, puis projet mesuré', () {
    final recent = project();
    var card = homeViewOf(budget(project: recent), testDay).project!;
    expect(card.usesPlannedRate, isTrue);
    expect(card.percent, 0);

    final old = project(createdOn: Day(2026, 12, 1));
    card = homeViewOf(
      budget(
        unallocated: 100000,
        project: old,
        then: [
          for (final month in [1, 2, 3, 4])
            movement(
              MovementKind.allocation,
              25000,
              from: Pocket.unallocated,
              to: old.pocket,
              on: Day(2027, month, 5),
            ),
        ],
      ),
      testDay,
    ).project!;
    expect(card.usesPlannedRate, isFalse);
    expect(card.percent, 20);
    expect(card.arrival, isNotNull);
  });

  testWidgets('rythme, solde et manque', (tester) async {
    final app = await pumpApp(
      tester,
      today: Day(2027, 4, 22),
      snapshot: budget(
        held: {food.pocket: 12000, rent.pocket: 40000, fun.pocket: 500},
      ),
    );
    expect(find.text('1${nb}300${nb}F/jour'), findsOneWidget);
    expect(find.text('40${nb}000${nb}F'), findsOneWidget);
    expect(find.text('500${nb}F'), findsOneWidget);
    expect(find.text('Créer un projet'), findsOneWidget);

    await app.repository.record([
      movement(
        MovementKind.expense,
        2500,
        from: fun.pocket,
        on: Day(2027, 4, 22),
      ),
    ]);
    await tester.pumpAndSettle();
    expect(find.byIcon(MilegoIcons.circleAlert), findsOneWidget);
    await app.tapText('il manque 2${nb}000${nb}F');
    expect(find.text('Il manque 2${nb}000${nb}F dans Loisirs'), findsOneWidget);
  });

  testWidgets('la date estimée dit sur quoi elle repose', (tester) async {
    await pumpApp(tester, snapshot: budget(project: project(target: 300000)));
    // 300 000 F at 1 000 F a day.
    expect(find.text('4 février 2028'), findsOneWidget);
    expect(find.text('Estimation selon ta cotisation prévue'), findsOneWidget);
  });

  testWidgets('créer un projet depuis l\'accueil', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    await app.tapText('Créer un projet');
    await tester.enterText(
      find.widgetWithText(TextField, 'Ton projet'),
      'Four',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Montant à réunir'),
      '90000',
    );
    await tester.pumpAndSettle();
    await app.pickDeadline();
    await app.tapText('Créer le projet');
    expect((await app.load()).mainProject!.name, 'Four');
    expect(find.text('Four'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('lisible en mode ${brightness.name} à 200 %', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final scale in [1.0, 2.0]) {
        await pumpApp(
          tester,
          brightness: brightness,
          textScale: scale,
          // High enough for the floating button not to cut a line of text.
          size: scale == 1 ? const Size(360, 1260) : const Size(360, 640),
          snapshot: budget(
            unallocated: 5000,
            project: project(),
            held: {food.pocket: 30000, rent.pocket: 40000, fun.pocket: 1000},
            then: [
              for (final (e, amount) in [(food, 25000), (fun, 5000)])
                movement(
                  MovementKind.expense,
                  amount,
                  from: e.pocket,
                  on: Day(2027, 4, 9),
                ),
            ],
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await tester.pumpWidget(const SizedBox());
      }
      semantics.dispose();
    });
  }
}
