import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/features/capsule_bar.dart';

import '../support.dart';

const _icons = [
  MilegoIcons.house,
  MilegoIcons.mail,
  MilegoIcons.flag,
  MilegoIcons.chartNoAxesColumn,
];
const _names = ['Accueil', 'Enveloppes', 'Projet', 'Bilan'];

void main() {
  final bar = find.byType(CapsuleBar);
  final pill = find.byKey(CapsuleBar.pill);
  final add = find.byTooltip('Nouvelle dépense');
  final ask = find.text("Je peux me l'offrir ?");
  Finder inBar(Finder f) => find.descendant(of: bar, matching: f);

  Future<TestApp> open(
    WidgetTester tester, {
    Size size = const Size(411, 860),
    double textScale = 1,
  }) => pumpApp(
    tester,
    snapshot: BudgetSnapshot(
      envelopes: [envelope('fun', name: 'Loisirs')],
      projects: [project()],
      journal: journalWith(unallocated: 5000),
    ),
    size: size,
    textScale: textScale,
  );

  /// The names that can be read in the bar.
  List<String> shown(WidgetTester tester) => [
    for (final name in _names)
      if (inBar(find.text(name)).evaluate().isNotEmpty &&
          tester
                  .widget<AnimatedOpacity>(
                    find.ancestor(
                      of: inBar(find.text(name)),
                      matching: find.byType(AnimatedOpacity),
                    ),
                  )
                  .opacity ==
              1)
        name,
  ];

  for (final size in const [Size(360, 640), Size(411, 860)]) {
    testWidgets('seul l\'onglet ouvert a son nom, ${size.width}', (
      tester,
    ) async {
      final app = await open(tester, size: size);
      for (final (i, icon) in _icons.indexed) {
        await app.tap(inBar(find.byIcon(icon)));
        expect(shown(tester), [_names[i]]);
        final around = tester.getRect(pill);
        for (final part in [find.text(_names[i]), find.byIcon(icon)]) {
          final rect = tester.getRect(inBar(part));
          expect(around.expandToInclude(rect), around);
        }
        for (final other in _icons) {
          if (other == icon) continue;
          final rect = tester.getRect(inBar(find.byIcon(other)));
          expect(around.overlaps(rect), isFalse);
        }
      }
    });
  }

  for (final (size, scale) in const [
    (Size(320, 640), 1.0),
    (Size(320, 640), 2.0),
    (Size(411, 860), 2.0),
  ]) {
    testWidgets('sans la place, les icônes suffisent, ${size.width}, $scale', (
      tester,
    ) async {
      final app = await open(tester, size: size, textScale: scale);
      for (final icon in _icons) {
        await app.tap(inBar(find.byIcon(icon)));
        expect(shown(tester), isEmpty);
        final around = tester.getRect(pill);
        final rect = tester.getRect(inBar(find.byIcon(icon)));
        expect(around.expandToInclude(rect), around);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('le + est sur la ligne des onglets, la question à l\'accueil', (
    tester,
  ) async {
    final app = await open(tester);
    expect(tester.getBottomLeft(ask).dy, lessThan(tester.getTopLeft(add).dy));
    for (final icon in _icons) {
      await app.tap(inBar(find.byIcon(icon)));
      expect(
        tester.getCenter(add).dy,
        moreOrLessEquals(tester.getCenter(pill).dy, epsilon: 1),
      );
      expect(tester.getRect(add).left, greaterThan(tester.getRect(pill).right));
      expect(ask, icon == MilegoIcons.house ? findsOneWidget : findsNothing);
    }
  });

  testWidgets('chaque onglet se lit et se touche', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, size: const Size(360, 640));
    for (final (i, name) in _names.indexed) {
      final tab = find.bySemanticsLabel('$name, onglet ${i + 1} sur 4');
      expect(tab, findsOneWidget);
      expect(
        tester.getSemantics(tab),
        isSemantics(isButton: true, isSelected: i == 0, hasTapAction: true),
      );
      final size = tester.getSize(tab);
      expect(size.shortestSide, greaterThanOrEqualTo(48));
    }
    semantics.dispose();
  });

  testWidgets('un appui long donne le nom', (tester) async {
    await open(tester);
    await tester.longPress(inBar(find.byIcon(MilegoIcons.flag)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Projet'), findsWidgets);
    expect(find.byTooltip('Projet'), findsOneWidget);
    expect(shown(tester), ['Accueil']);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  for (final isReduced in [false, true]) {
    testWidgets('la pastille glisse, sauf sans animations : $isReduced', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: isReduced);
      await open(tester);
      final seen = <double>{};
      await tester.tap(inBar(find.byIcon(MilegoIcons.chartNoAxesColumn)));
      await tester.pump();
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        seen.add(tester.getTopLeft(pill).dx);
      }
      expect(seen.length, isReduced ? 1 : greaterThan(5));
    });
  }
}
