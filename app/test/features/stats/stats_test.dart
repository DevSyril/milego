import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/features/stats/stats_view.dart';

import '../../support.dart';

void main() {
  final fun = envelope('fun', name: 'Loisirs');
  final moto = project();

  UsageEvent entry(Day on, [int? millis]) =>
      UsageEvent(UsageKind.entry, on, millis: millis);

  BudgetSnapshot budget([List<UsageEvent> usage = const []]) => BudgetSnapshot(
    envelopes: [fun],
    projects: [moto],
    usage: usage,
    journal: journalWith(
      held: {fun.pocket: 42000, moto.pocket: 60000},
      then: [
        movement(MovementKind.expense, 500, from: moto.pocket),
        Movement(
          id: 'back',
          kind: MovementKind.transfer,
          date: testDay,
          amount: 500,
          from: fun.pocket,
          to: moto.pocket,
          isRepayment: true,
        ),
        movement(MovementKind.closing, 10, from: fun.pocket, to: moto.pocket),
        movement(MovementKind.transfer, 10, from: fun.pocket, to: moto.pocket),
      ],
    ),
  );

  group('calcul', () {
    int? median(List<int?> millis) => statsOf(
      budget([for (final m in millis) entry(testDay, m)]),
      testDay,
    ).medianEntryMillis;

    test('temps médian', () {
      expect(median([4000, 20000, 6000]), 6000);
      expect(median([4000, 6000, null]), 5000);
      expect(median([]), isNull);
    });

    test('semaines depuis le début du budget', () {
      final s = budget([
        entry(Day(2027, 4, 1)),
        entry(Day(2027, 4, 7)),
        entry(Day(2027, 4, 15)),
      ]);
      expect(statsOf(s, Day(2027, 4, 15)).entriesPerWeek, [2, 0, 1]);
      expect(statsOf(BudgetSnapshot.empty, testDay).entriesPerWeek, [0]);
    });

    test(
      'l\'argent donné au projet au démarrage n\'est pas une cotisation',
      () {
        var n = 0;
        final s = BudgetSnapshot(
          projects: [moto],
          journal: Journal(
            openBudget(
              available: 9000,
              amounts: {moto.pocket: 4000},
              on: testDay,
              newId: () => 'o${n++}',
            ),
          ),
        );
        expect(statsOf(s, testDay).contributionCount, 0);
      },
    );

    test('cotisations : ni remboursement, ni fin de période', () {
      expect(statsOf(budget(), testDay).contributionCount, 2);
    });
  });

  testWidgets('chaque nouvelle dépense est mesurée, pas une modification', (
    tester,
  ) async {
    final app = await pumpApp(tester, snapshot: budget());
    await app.tap(find.byTooltip('Nouvelle dépense'));
    app.pass(const Duration(seconds: 7));
    await app.type('500');
    await app.tapText('Loisirs');
    var usage = (await app.load()).usage;
    expect(
      [for (final u in usage) (u.kind, u.on, u.millis)],
      [(UsageKind.entry, testDay, 7000)],
    );
    // The message goes away before the end of the list is needed.
    await tester.pump(const Duration(seconds: 7));
    await app.openHistory();
    await app.tap(find.byTooltip('Actions').first);
    await app.tapText('Modifier');
    await app.type('0');
    await app.tapText('Loisirs');
    usage = (await app.load()).usage;
    expect(usage, hasLength(1));
  });

  testWidgets('une horloge reculée ne donne pas de durée', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    await app.tap(find.byTooltip('Nouvelle dépense'));
    app.pass(const Duration(seconds: -7));
    await app.type('500');
    await app.tapText('Loisirs');
    expect((await app.load()).usage.single.millis, isNull);
  });

  testWidgets('une mesure perdue ne gêne pas la dépense', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    await app.failWrites(only: 'usage_events');
    await app.tap(find.byTooltip('Nouvelle dépense'));
    await app.type('500');
    await app.tapText('Loisirs');
    expect(tester.takeException(), isNull);
    final s = await app.load();
    expect(s.journal.balance(fun.pocket), 40980);
    expect(s.usage, isEmpty);
  });

  testWidgets('« Je peux me l\'offrir ? » compte une fois par ouverture', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(),
      size: const Size(360, 1000),
    );
    await app.tapText("Je peux me l'offrir ?");
    await app.back();
    expect((await app.load()).usage, isEmpty);
    await app.tapText("Je peux me l'offrir ?");
    await app.fill('Prix', '500');
    await app.tap(find.widgetWithText(ChoiceChip, 'Loisirs'));
    await app.fill('Prix', '700');
    expect((await app.load()).usage.single.kind, UsageKind.afford);

    // The purchase is an expense like any other, without a duration.
    await app.tapText("Enregistrer l'achat");
    final last = (await app.load()).usage.last;
    expect((last.kind, last.on, last.millis), (UsageKind.entry, testDay, null));
  });

  testWidgets('l\'écran n\'a aucun montant, même à 200 %', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget([
        entry(testDay, 6400),
        UsageEvent(UsageKind.afford, testDay),
      ]),
      textScale: 2,
    );
    await app.tap(find.byTooltip('Réglages'));
    await app.tapText('Mes statistiques');
    expect(find.text('6,4 s'), findsOneWidget);
    expect(find.text('1 fois'), findsOneWidget);
    expect(find.text('2 fois'), findsOneWidget);
    expect(find.textContaining('\u202FF'), findsNothing);
    expect(find.textContaining('restent sur ton téléphone'), findsOneWidget);
  });
}
