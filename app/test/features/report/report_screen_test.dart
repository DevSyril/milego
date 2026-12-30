import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_colors.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/features/report/report_view.dart';
import 'package:milego/features/report/share_colors.dart';

import '../../support.dart';

const nb = '\u202F';

void main() {
  const names = [
    'Alimentation',
    'Transport',
    'Loisirs',
    'Santé',
    'Communication',
    'Famille',
    'Cadeaux',
  ];
  final envelopes = [
    for (final (i, name) in names.indexed)
      envelope('e$i', name: name, position: i),
  ];

  BudgetSnapshot budget({
    int count = 7,
    BudgetSettings settings = const BudgetSettings(),
  }) => BudgetSnapshot(
    envelopes: envelopes,
    settings: settings,
    journal: Journal([
      movement(
        MovementKind.opening,
        90000,
        to: Pocket.unallocated,
        on: Day(2027, 2, 1),
      ),
      movement(
        MovementKind.income,
        50000,
        to: Pocket.unallocated,
        on: Day(2027, 4, 1),
        note: 'Salaire',
      ),
      for (var i = 0; i < count; i++)
        movement(
          MovementKind.expense,
          7000 - i * 1000,
          from: envelopes[i].pocket,
          on: Day(2027, 4, 2 + i),
          id: 'x$i',
        ),
      movement(
        MovementKind.expense,
        3000,
        from: envelopes[0].pocket,
        on: Day(2027, 3, 3),
        id: 'march',
      ),
    ]),
  );

  Future<TestApp> open(
    WidgetTester tester,
    BudgetSnapshot s, {
    double textScale = 1,
    Size size = const Size(360, 640),
  }) async {
    final app = await pumpApp(
      tester,
      snapshot: s,
      textScale: textScale,
      size: size,
    );
    await app.tap(find.byIcon(MilegoIcons.chartNoAxesColumn));
    return app;
  }

  testWidgets('le mois : total, parts, revenu et petites poches repliées', (
    tester,
  ) async {
    final app = await open(tester, budget());
    expect(find.text('avril'), findsOneWidget);
    expect(find.text('28${nb}000${nb}F'), findsOneWidget);
    expect(find.text('50${nb}000${nb}F reçus'), findsOneWidget);
    expect(find.text('Salaire'), findsOneWidget);
    expect(
      find.text(
        "25${nb}000${nb}F de plus qu'au même moment du mois d'avant.",
      ),
      findsOneWidget,
    );
    expect(find.text('Cadeaux'), findsNothing);
    await app.tapText('Autres (2)');
    expect(find.text('Cadeaux'), findsOneWidget);
  });

  testWidgets('une seule petite poche n\'est pas repliée', (tester) async {
    await open(tester, budget(count: 6));
    expect(find.textContaining('Autres'), findsNothing);
    expect(find.text('Famille'), findsOneWidget);
  });

  testWidgets('changer de période', (tester) async {
    final app = await open(tester, budget());
    bool canGo(String tooltip) =>
        tester
            .widget<IconButton>(
              find.ancestor(
                of: find.byTooltip(tooltip),
                matching: find.byType(IconButton),
              ),
            )
            .onPressed !=
        null;
    expect(canGo('Période suivante'), isFalse);
    await app.tap(find.byTooltip('Période précédente'));
    expect(find.text('mars'), findsOneWidget);
    expect(find.text('3${nb}000${nb}F'), findsWidgets);
    expect(find.text('Aucun revenu noté sur cette période.'), findsOneWidget);
    await app.tap(find.byTooltip('Période précédente'));
    expect(
      find.text('Aucune dépense notée sur cette période.'),
      findsOneWidget,
    );
    expect(canGo('Période précédente'), isFalse);
    await app.tapText('Année');
    expect(find.text('2027'), findsOneWidget);
    expect(find.text('31${nb}000${nb}F'), findsOneWidget);
  });

  testWidgets('une poche ouvre ses mouvements, que l\'on corrige', (
    tester,
  ) async {
    final app = await open(tester, budget());
    await app.tapText('Alimentation');
    // Neither March nor the other envelopes.
    expect(find.byTooltip('Actions'), findsOneWidget);
    await app.tap(find.byTooltip('Actions'));
    await app.tapText('Supprimer');
    expect(find.text('Plus rien ici sur cette période.'), findsOneWidget);
    await app.tapText('Annuler');
    expect(find.byTooltip('Actions'), findsOneWidget);
    await app.back();
    expect(find.text('28${nb}000${nb}F'), findsOneWidget);
  });

  testWidgets('les barres : la plus haute, puis celle que l\'on touche', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final app = await open(tester, budget(), size: const Size(360, 1400));
    expect(find.text('Du 1er au 4 avril'), findsOneWidget);
    await app.tapText('5-11');
    expect(find.text('Du 5 au 11 avril'), findsOneWidget);
    expect(find.text('10${nb}000${nb}F'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Graphique des dépenses')),
      isSemantics(value: 'du 5 au 11 avril : 10${nb}000${nb}F'),
    );
    semantics.dispose();
  });

  testWidgets('montants masqués : ni écrits, ni lus', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(
      tester,
      budget(settings: const BudgetSettings(hidesAmounts: true)),
      size: const Size(360, 2000),
    );
    expect(find.textContaining('${nb}F'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('${nb}F')), findsNothing);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Graphique des dépenses'))
          .value,
      endsWith('montant masqué'),
    );
    semantics.dispose();
  });

  for (final size in const [Size(320, 640), Size(360, 640), Size(390, 844)]) {
    testWidgets('texte à 200 %, $size', (tester) async {
      final app = await open(tester, budget(), textScale: 2, size: size);
      for (final span in ['Semaine', 'Année']) {
        await app.tapText(span);
      }
      await app.openHistory();
    });
  }

  test('les couleurs : une par poche, stables d\'une période à l\'autre', () {
    Share share(String id, String name, [int amount = 1]) =>
        Share(Pocket.envelope(id), name, amount);
    final c = MilegoColors.light;
    final april = colorsOf([share('a', 'Loyer', 9), share('b', 'Santé')], c);
    final march = colorsOf([share('b', 'Santé', 9), share('a', 'Loyer')], c);
    expect(march, april);
    final many = colorsOf([
      for (var i = 0; i < 5; i++) share('$i', 'Divers $i'),
    ], c);
    expect(many.values.toSet(), hasLength(5));
  });
}
