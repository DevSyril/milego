import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/features/project/project_carousel.dart';

import '../../support.dart';

const nb = '\u202F';

Project named(
  String name, {
  int monthly = 30000,
  ProjectStatus status = ProjectStatus.active,
  int month = 2,
}) => Project(
  id: name.toLowerCase(),
  name: name,
  target: 100000,
  plannedMonthly: monthly,
  createdOn: Day(2027, month, 20),
  status: status,
  funding: monthly > 0 ? FixedFunding(monthly) : null,
);

int selected(WidgetTester tester) =>
    tester.widget<ProjectCarousel>(find.byType(ProjectCarousel)).selected;

void main() {
  final moto = named('Moto');
  final computer = named('Ordinateur', month: 3);
  final trip = named('Voyage', month: 3, status: ProjectStatus.paused);
  final studies = named('Études', month: 3);

  BudgetSnapshot budget(
    List<Project> projects, {
    int unallocated = 20000,
    int envelopeMoney = 1000,
    int saved = 20000,
    String? main = 'moto',
  }) => BudgetSnapshot(
    envelopes: [envelope('fun', name: 'Loisirs')],
    projects: projects,
    settings: BudgetSettings(mainProjectId: main),
    journal: journalWith(
      unallocated: unallocated,
      held: {
        if (envelopeMoney > 0) const Pocket.envelope('fun'): envelopeMoney,
        for (final p in projects) p.pocket: saved,
      },
    ),
  );

  Future<TestApp> open(
    WidgetTester tester,
    BudgetSnapshot s, {
    double textScale = 1,
    Size size = const Size(360, 1700),
  }) async {
    final app = await pumpApp(
      tester,
      snapshot: s,
      textScale: textScale,
      size: size,
    );
    await app.tap(find.byIcon(MilegoIcons.flag));
    return app;
  }

  testWidgets('avec un seul projet, rien de plus qu\'un bouton', (
    tester,
  ) async {
    final app = await open(tester, budget([moto]));
    expect(find.byType(ProjectCarousel), findsNothing);
    expect(find.text('Projet principal'), findsNothing);
    await app.tapText('Nouveau projet');
    expect(find.text('Créer le projet'), findsOneWidget);
  });

  testWidgets('choisir un autre projet et en faire le principal', (
    tester,
  ) async {
    final app = await open(tester, budget([moto, computer, trip]));
    expect(find.text('Projet principal'), findsOneWidget);
    expect(find.text('En pause'), findsOneWidget);
    expect(find.text('Mettre Moto en pause'), findsOneWidget);
    await app.tapText('Ordinateur');
    await app.tapText('En faire le projet principal');
    expect((await app.load()).mainProject!.id, 'ordinateur');
    // Its card is now the first one, and still the chosen one.
    expect(selected(tester), 0);
    expect(find.text('Mettre Ordinateur en pause'), findsOneWidget);
    // The one in pause cannot be the main one.
    await app.tapText('Voyage');
    expect(find.text('Reprendre'), findsOneWidget);
    expect(find.text('En faire le projet principal'), findsNothing);
  });

  testWidgets('cotiser à un autre projet que le principal', (tester) async {
    final app = await open(tester, budget([moto, computer]));
    await app.tapText('Ordinateur');
    await app.tapText('Cotiser');
    await tester.enterText(find.widgetWithText(TextField, 'Montant'), '10000');
    await tester.pumpAndSettle();
    expect(find.text('Ordinateur avance de 10 jours'), findsOneWidget);
    await app.tapText('Déplacer');
    final j = (await app.load()).journal;
    expect(j.balance(computer.pocket), 30000);
    expect(j.balance(moto.pocket), 20000);
  });

  testWidgets('un quatrième projet demande une pause', (tester) async {
    final app = await open(tester, budget([moto, computer, studies, trip]));
    await app.tapText('Nouveau projet');
    expect(find.text('Déjà 3 projets actifs'), findsOneWidget);
    await app.tapText('Annuler');
    expect((await app.load()).activeProjects, hasLength(3));

    await app.tapText('Voyage');
    await app.tapText('Reprendre');
    await app.tapText('Mettre Études en pause');
    expect(
      [for (final p in (await app.load()).activeProjects) p.id],
      ['moto', 'ordinateur', 'voyage'],
    );
  });

  testWidgets('terminer le projet choisi revient au premier', (tester) async {
    final app = await open(tester, budget([moto, computer]));
    await app.tapText('Ordinateur');
    await app.tapText('Terminer le projet');
    await app.tapText('Terminer');
    expect(find.byType(ProjectCarousel), findsNothing);
    expect(find.text('Moto'), findsOneWidget);
    await app.tapText('Annuler');
    expect(find.byType(ProjectCarousel), findsOneWidget);
    expect((await app.load()).mainProject!.id, 'moto');
  });

  testWidgets('archiver le projet choisi revient au premier', (tester) async {
    final app = await open(tester, budget([moto, computer], saved: 0));
    await app.tapText('Ordinateur');
    await app.tapText('Archiver');
    await app.tapText('Archiver le projet');
    expect(find.byType(ProjectCarousel), findsNothing);
    expect(find.text('Moto'), findsOneWidget);
  });

  testWidgets('un revenu sert tous les projets actifs', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget([moto, computer, trip], unallocated: 0),
      size: const Size(360, 1400),
    );
    await app.tapText('Argent reçu');
    await tester.enterText(
      find.widgetWithText(TextField, 'Montant reçu'),
      '45000',
    );
    await tester.pumpAndSettle();
    await app.tapText('Continuer');
    expect(find.text('Voyage'), findsNothing);
    await app.tapText('Confirmer');
    final j = (await app.load()).journal;
    // Each already got 20 000 this month, out of 30 000.
    expect(j.balance(moto.pocket), 30000);
    expect(j.balance(computer.pocket), 30000);
    expect(j.balance(trip.pocket), 20000);
  });

  group('« Je peux me l\'offrir ? »', () {
    Future<TestApp> ask(WidgetTester tester, String price) async {
      final app = await pumpApp(
        tester,
        snapshot: budget([moto, computer], unallocated: 0),
        size: const Size(360, 1400),
      );
      await app.tapText("Je peux me l'offrir ?");
      await tester.enterText(find.widgetWithText(TextField, 'Prix'), price);
      await tester.pumpAndSettle();
      await app.tapText('Loisirs');
      return app;
    }

    testWidgets('pas de question quand l\'enveloppe suffit', (tester) async {
      await ask(tester, '500');
      expect(find.text('Quel projet complète ?'), findsNothing);
    });

    testWidgets('le principal, ou un autre d\'un toucher', (tester) async {
      final app = await ask(tester, '6000');
      expect(
        find.text('Possible, mais Moto recule de 5 jours'),
        findsOneWidget,
      );
      await app.tapText('Ordinateur');
      expect(
        find.text('Possible, mais Ordinateur recule de 5 jours'),
        findsOneWidget,
      );
      expect(
        find.text("5${nb}000${nb}F viennent d'Ordinateur."),
        findsOneWidget,
      );
      await app.tapText("Enregistrer l'achat");
      final j = (await app.load()).journal;
      expect(j.balance(computer.pocket), 15000);
      expect(j.balance(moto.pocket), 20000);
    });

    testWidgets('un seul projet complète, jamais deux', (tester) async {
      await ask(tester, '30000');
      expect(find.text('Pas maintenant'), findsOneWidget);
      expect(find.text('Quel projet complète ?'), findsOneWidget);
    });
  });

  for (final size in const [Size(320, 640), Size(360, 640)]) {
    testWidgets('tout tient à 200 %, $size', (tester) async {
      final app = await open(
        tester,
        budget([moto, computer, studies, trip]),
        textScale: 2,
        size: size,
      );
      await app.tapText('Nouveau projet');
      await app.tapText('Annuler');
      await app.tapText('Ordinateur');
      expect(find.text('En faire le projet principal'), findsOneWidget);
    });
  }
}
