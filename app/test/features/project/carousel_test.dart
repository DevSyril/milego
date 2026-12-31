import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/features/project/project_card_face.dart';
import 'package:milego/features/project/project_carousel.dart';

import '../../support.dart';

Project named(String name, {int month = 2, String description = ''}) => Project(
  id: name.toLowerCase(),
  name: name,
  target: 100000,
  plannedMonthly: 30000,
  createdOn: Day(2027, month, 20),
  description: description,
);

void main() {
  BudgetSnapshot budget(List<Project> projects) => BudgetSnapshot(
    envelopes: [envelope('fun', name: 'Loisirs')],
    projects: projects,
    settings: const BudgetSettings(mainProjectId: 'moto'),
    journal: journalWith(
      unallocated: 20000,
      held: {for (final p in projects) p.pocket: 20000},
    ),
  );
  final three = [
    named('Moto'),
    named('Études', month: 3),
    named('Voyage', month: 4),
  ];

  Future<TestApp> open(
    WidgetTester tester,
    List<Project> projects, {
    double textScale = 1,
    Size size = const Size(360, 1900),
  }) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(projects),
      textScale: textScale,
      size: size,
    );
    await app.tap(find.byIcon(MilegoIcons.flag));
    return app;
  }

  int selected(WidgetTester tester) =>
      tester.widget<ProjectCarousel>(find.byType(ProjectCarousel)).selected;

  Future<void> swipe(WidgetTester tester, double dx) async {
    await tester.fling(find.byType(ProjectCarousel), Offset(dx, 0), 1000);
    await tester.pumpAndSettle();
  }

  testWidgets('glisser change de projet, une carte à la fois', (tester) async {
    final app = await open(tester, three);
    expect(selected(tester), 0);
    expect(find.text('Projet principal'), findsOneWidget);
    await swipe(tester, -200);
    expect(selected(tester), 1);
    expect(find.text('Mettre Études en pause'), findsOneWidget);
    // The card sits at the margin.
    expect(tester.getTopLeft(find.byType(ProjectCardFace).at(1)).dx, 24);
    await app.tapText('Cotiser');
    await app.fill('Montant', '5000');
    await app.tapText('Déplacer');
    final j = (await app.load()).journal;
    expect(j.balance(const Pocket.project('études')), 25000);
    // Still there after the money moved.
    expect(selected(tester), 1);
    await swipe(tester, -200);
    expect(selected(tester), 2);
    await swipe(tester, -200);
    expect(selected(tester), 2);
    await swipe(tester, 200);
    expect(selected(tester), 1);
  });

  testWidgets('toucher la carte d\'à côté la choisit', (tester) async {
    await open(tester, three);
    await tester.tapAt(
      tester.getTopLeft(find.byType(ProjectCardFace).at(1)) +
          const Offset(8, 40),
    );
    await tester.pumpAndSettle();
    expect(selected(tester), 1);
  });

  testWidgets('deux choix rapides ne passent pas par les autres cartes', (
    tester,
  ) async {
    await open(tester, three);
    void choose(int i) => tester
        .widget<GestureDetector>(
          find
              .ancestor(
                of: find.byType(ProjectCardFace).at(i),
                matching: find.byType(GestureDetector),
              )
              .first,
        )
        .onTap!();
    choose(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    choose(2);
    final seen = <int>{};
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      seen.add(selected(tester));
    }
    expect(seen, {2});
    expect(tester.getTopLeft(find.byType(ProjectCardFace).at(2)).dx, 24);
  });

  testWidgets('chaque carte dit sa place', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, three);
    expect(find.bySemanticsLabel(RegExp('^Projet 1 sur 3')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('un nouveau projet est choisi', (tester) async {
    final app = await open(tester, [three.first]);
    expect(find.byType(ProjectCarousel), findsNothing);
    await app.tapText('Nouveau projet');
    await app.fill('Ton projet', 'Terrain');
    await app.fill('Montant à réunir', '900000');
    await app.pickDeadline();
    await app.tapText('Créer le projet');
    expect(find.text('Mettre Terrain en pause'), findsOneWidget);
    expect(selected(tester), 1);
  });

  testWidgets('l\'accueil ouvre son projet, pas le dernier vu', (tester) async {
    final app = await open(tester, three);
    await swipe(tester, -200);
    await app.tap(find.byIcon(MilegoIcons.house));
    await app.tapText('Moto');
    expect(selected(tester), 0);
  });

  testWidgets('la description se saisit et se lit', (tester) async {
    final app = await open(tester, [three.first]);
    expect(find.text('Description'), findsNothing);
    await app.tapText('Ajuster le projet');
    await app.fill('Description', 'Une Honda.\nRévisée.');
    await app.tapText('Enregistrer');
    expect(find.text('Une Honda.\nRévisée.'), findsOneWidget);
    expect((await app.load()).projects.single.description, contains('Honda'));
  });

  for (final size in const [Size(320, 640), Size(360, 640)]) {
    testWidgets('tout tient à 200 %, $size', (tester) async {
      final long = 'Études de couture à Lomé, deuxième année'.padRight(40, 'e');
      final app = await open(
        tester,
        [named('Moto'), named(long, month: 3, description: 'mot ' * 100)],
        textScale: 2,
        size: size,
      );
      await app.tapText(long);
      expect(selected(tester), 1);
      expect(tester.takeException(), isNull);
    });
  }
}
