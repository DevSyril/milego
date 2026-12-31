import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/hourglass.dart';
import 'package:milego/core/milego_icons.dart';

import '../../support.dart';

const nb = '\u202F';

void main() {
  Project moto({
    Day? deadline,
    int planned = 30000,
    List<Suspension> stops = const [],
    ProjectStatus status = ProjectStatus.active,
  }) => Project(
    id: 'moto',
    name: 'Moto',
    target: 100000,
    plannedMonthly: planned,
    createdOn: Day(2027, 3, 31),
    deadline: deadline,
    suspensions: stops,
    status: status,
  );

  Future<TestApp> open(
    WidgetTester tester,
    Project project, {
    int saved = 40000,
    bool inTab = true,
    double textScale = 1,
    Size size = const Size(360, 2200),
  }) async {
    final app = await pumpApp(
      tester,
      textScale: textScale,
      size: size,
      snapshot: BudgetSnapshot(
        envelopes: [envelope('fun', name: 'Loisirs')],
        projects: [project],
        journal: journalWith(unallocated: 20000, held: {project.pocket: saved}),
      ),
    );
    if (inTab) await app.tap(find.byIcon(MilegoIcons.flag));
    return app;
  }

  testWidgets('en retard : le dire, et ce qu\'il faut par mois', (
    tester,
  ) async {
    // 60 000 F are missing: 60 days at the planned pace.
    final app = await open(tester, moto(deadline: testDay.addDays(50)));
    expect(find.byType(Hourglass), findsOneWidget);
    expect(find.text('50 jours'), findsOneWidget);
    expect(find.text('avant le 30 mai'), findsOneWidget);
    expect(
      find.text('Arrivée estimée : 9 juin · 10 jours trop tard'),
      findsOneWidget,
    );
    expect(
      find.text("Pour être à l'heure : 36${nb}000${nb}F par mois"),
      findsOneWidget,
    );
    await app.tapText('Ajuster ma cotisation');
    // Nothing is changed before the user saves.
    expect((await app.load()).projects.single.plannedMonthly, 30000);
    await app.tapText('Enregistrer');
    expect((await app.load()).projects.single.plannedMonthly, 36000);
    expect(find.text("Arrivée estimée : 30 mai · à l'heure"), findsOneWidget);
    expect(find.text('Ajuster ma cotisation'), findsNothing);
  });

  testWidgets('en avance, aucun conseil', (tester) async {
    await open(tester, moto(deadline: testDay.addDays(61)));
    expect(
      find.text("Arrivée estimée : 9 juin · 1 jour d'avance"),
      findsOneWidget,
    );
    expect(find.textContaining("Pour être à l'heure"), findsNothing);
  });

  testWidgets('demain, puis aujourd\'hui, puis passée', (tester) async {
    final app = await open(tester, moto(deadline: testDay.addDays(1)));
    expect(find.text('Demain'), findsOneWidget);
    expect(
      find.text("Pour être à l'heure : 60${nb}000${nb}F d'ici là"),
      findsOneWidget,
    );
    await app.goTo(testDay.addDays(1));
    expect(find.text("C'est aujourd'hui"), findsOneWidget);
    await app.goTo(testDay.addDays(4));
    expect(find.text('Échéance passée'), findsOneWidget);
    expect(find.text('depuis 3 jours'), findsOneWidget);
    expect(find.textContaining('trop tard'), findsNothing);
    await app.tapText('Choisir une nouvelle échéance');
    expect(find.text('Ajuster le projet'), findsOneWidget);
  });

  testWidgets('suspendu ou en pause, le temps continue', (tester) async {
    final app = await open(
      tester,
      moto(
        deadline: testDay.addDays(90),
        stops: [Suspension(testDay, testDay.addDays(10))],
      ),
    );
    expect(find.text('90 jours'), findsOneWidget);
    expect(find.textContaining('Suspendu'), findsOneWidget);
    await app.repository.saveProject(
      moto(deadline: testDay.addDays(90), status: ProjectStatus.paused),
    );
    await tester.pumpAndSettle();
    expect(find.text('90 jours'), findsOneWidget);
    expect(find.text('En pause'), findsOneWidget);
  });

  testWidgets('objectif atteint : plus de compte à rebours', (tester) async {
    await open(tester, moto(deadline: testDay.addDays(50)), saved: 100000);
    expect(find.text('Objectif atteint'), findsWidgets);
    expect(find.byType(Hourglass), findsNothing);
  });

  testWidgets('l\'accueil montre aussi le compte à rebours', (tester) async {
    await open(tester, moto(deadline: testDay.addDays(50)), inTab: false);
    expect(find.text('50 jours'), findsOneWidget);
    expect(find.byType(Hourglass), findsOneWidget);
  });

  testWidgets('un ancien projet peut en choisir une', (tester) async {
    final app = await open(tester, moto());
    expect(find.byType(Hourglass), findsNothing);
    await app.tapText('Choisir une échéance');
    // Other changes do not need one.
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Enregistrer'),
          )
          .onPressed,
      isNotNull,
    );
    await app.pickDeadline();
    await app.tapText('Enregistrer');
    expect((await app.load()).projects.single.deadline, Day(2027, 10, 10));
    expect(find.text('183 jours'), findsOneWidget);
  });

  testWidgets('un nouveau projet en a besoin', (tester) async {
    final app = await open(tester, moto());
    await app.tapText('Nouveau projet');
    await app.fill('Ton projet', 'Terrain');
    await app.fill('Montant à réunir', '183000');
    final create = find.widgetWithText(FilledButton, 'Créer le projet');
    expect(tester.widget<FilledButton>(create).onPressed, isNull);
    await app.pickDeadline();
    expect(
      find.text("Pour être à l'heure : 30${nb}000${nb}F par mois"),
      findsOneWidget,
    );
    await app.tap(create);
    expect((await app.load()).projects.last.deadline, Day(2027, 10, 10));
  });

  testWidgets('l\'échéance est dans le calendrier', (tester) async {
    final app = await open(tester, moto(deadline: Day(2027, 4, 25)));
    await app.tapText('25');
    expect(find.text('Échéance'), findsWidgets);
  });

  test('le sable passe d\'un côté à l\'autre', () {
    expect(sandLevels(0), (1, 0));
    expect(sandLevels(1), (0, 1));
    final (top, bottom) = sandLevels(.5);
    // The bulbs are wider at the caps: half the sand fills more than half of
    // the top, and less than half of the bottom.
    expect(top, greaterThan(.5));
    expect(bottom, lessThan(.5));
  });

  for (final size in const [Size(320, 640), Size(360, 640)]) {
    testWidgets('tout tient à 200 %, $size', (tester) async {
      final app = await open(
        tester,
        moto(deadline: testDay.addDays(50)),
        textScale: 2,
        size: size,
      );
      await app.tapText('Ajuster ma cotisation');
      expect(tester.takeException(), isNull);
      await app.back();
      await app.tap(find.byIcon(MilegoIcons.house));
      expect(tester.takeException(), isNull);
    });
  }
}
