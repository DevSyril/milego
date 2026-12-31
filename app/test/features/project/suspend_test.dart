import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';

import '../../support.dart';

Project named(String name, {int month = 2, Suspension? stop}) => Project(
  id: name.toLowerCase(),
  name: name,
  target: 100000,
  plannedMonthly: 30000,
  createdOn: Day(2027, month, 20),
  funding: FixedFunding(30000),
  suspensions: [?stop],
);

void main() {
  final may = Day(2027, 5, 10);
  final now = Suspension(testDay, may);
  final later = Suspension(Day(2027, 4, 20), Day(2027, 5, 20));

  BudgetSnapshot budget(
    List<Project> projects, {
    List<StoredChallenge> challenges = const [],
    List<Movement> then = const [],
  }) => BudgetSnapshot(
    envelopes: [envelope('fun', name: 'Loisirs')],
    projects: projects,
    challenges: challenges,
    settings: const BudgetSettings(mainProjectId: 'moto'),
    journal: journalWith(
      unallocated: 20000,
      held: {
        const Pocket.envelope('fun'): 9000,
        for (final p in projects) p.pocket: 20000,
      },
      then: then,
    ),
  );

  Future<TestApp> open(WidgetTester tester, List<Project> projects) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(projects),
      size: const Size(360, 1900),
    );
    await app.tap(find.byIcon(MilegoIcons.flag));
    return app;
  }

  /// In the month the picker shows.
  Future<void> pick(TestApp app, String button, String day) async {
    await app.tapText(button);
    await app.tapText(day);
    await app.tapText('OK');
  }

  testWidgets('avec deux projets, l\'écran reste sur celui qu\'on arrête', (
    tester,
  ) async {
    final app = await open(tester, [named('Moto'), named('Études', month: 3)]);
    await app.tapText('Suspendre pour une période');
    await pick(app, 'Choisir la date de reprise', '20');
    await app.tapText('Suspendre');
    expect(find.text('Mettre Moto en pause'), findsOneWidget);
    await app.tapText('Reprendre maintenant');
    expect(find.text('Mettre Moto en pause'), findsOneWidget);
    await app.tapText('Mettre Moto en pause');
    expect(find.text('Reprendre'), findsOneWidget);
    await app.tapText('Reprendre');
    expect(find.text('Mettre Moto en pause'), findsOneWidget);
  });

  testWidgets('suspendre du jour jusqu\'à une date', (tester) async {
    final app = await open(tester, [named('Moto')]);
    await app.tapText('Suspendre pour une période');
    expect(find.text("Début : aujourd'hui"), findsOneWidget);
    expect(isEnabled(tester, 'Suspendre'), isFalse);
    await pick(app, 'Choisir la date de reprise', '30');
    expect(find.text('Reprise : 30 avril'), findsOneWidget);
    expect(
      find.text('Ton projet reprendra tout seul le 30 avril.'),
      findsOneWidget,
    );
    await app.tapText('Suspendre');
    expect((await app.load()).projects.single.suspensions, [
      Suspension(testDay, Day(2027, 4, 30)),
    ]);
    expect(find.text('Suspendu'), findsOneWidget);
    expect(find.textContaining('Reprend le 30 avril'), findsOneWidget);
  });

  testWidgets('la date d\'arrivée tient compte de l\'arrêt', (tester) async {
    await open(tester, [named('Moto', stop: now)]);
    expect(find.text('Suspendu'), findsOneWidget);
    // 80 days of saving after the 10th of May.
    expect(
      find.text('Reprend le 10 mai · arrivée vers le 29 juillet'),
      findsOneWidget,
    );
  });

  testWidgets('le projet reprend tout seul', (tester) async {
    final app = await open(tester, [named('Moto', stop: now)]);
    expect(find.text('Cotiser'), findsNothing);
    expect(find.text('Reprendre maintenant'), findsOneWidget);
    await app.goTo(may);
    expect(find.text('Cotiser'), findsOneWidget);
    expect(find.text('Suspendu'), findsNothing);
    expect((await app.load()).projects.single.suspensions, [now]);
  });

  testWidgets('reprendre plus tôt', (tester) async {
    final app = await open(tester, [named('Moto', stop: now)]);
    await app.goTo(Day(2027, 4, 15));
    await app.tapText('Reprendre maintenant');
    expect(find.text('Cotiser'), findsOneWidget);
    expect((await app.load()).projects.single.suspensions, [
      Suspension(testDay, Day(2027, 4, 15)),
    ]);
  });

  testWidgets('une suspension à venir se modifie et s\'annule', (tester) async {
    final app = await open(tester, [named('Moto', stop: later)]);
    expect(
      find.text('Suspendu à partir du 20 avril, reprise le 20 mai'),
      findsOneWidget,
    );
    expect(find.text('Cotiser'), findsOneWidget);
    await app.tapText('Modifier la suspension');
    expect(find.text('Début : 20 avril'), findsOneWidget);
    // A start after the return empties it.
    await app.tapText('Début : 20 avril');
    await app.tap(find.byTooltip('Mois suivant'));
    await app.tapText('25');
    await app.tapText('OK');
    expect(find.text('Début : 25 mai'), findsOneWidget);
    expect(find.text('Choisir la date de reprise'), findsOneWidget);
    await app.back();
    await app.tapText('Annuler la suspension');
    expect((await app.load()).projects.single.suspensions, isEmpty);
  });

  testWidgets('une suspension lointaine se rapproche', (tester) async {
    final app = await open(tester, [
      named('Moto', stop: Suspension(Day(2032, 12, 1), Day(2037, 6, 1))),
    ]);
    await app.tapText('Modifier la suspension');
    await app.tapText('Début : 1er décembre 2032');
    await app.tapText('décembre 2032');
    await app.tapText('2027');
    await app.tapText('15');
    await app.tapText('OK');
    await app.tapText('Reprise : 1er juin 2037');
    expect(tester.takeException(), isNull);
    await app.tapText('20');
    await app.tapText('OK');
    expect(find.text('Reprise : 20 juin 2037'), findsOneWidget);
  });

  testWidgets('le début se choisit encore après minuit', (tester) async {
    final app = await open(tester, [named('Moto')]);
    await app.tapText('Suspendre pour une période');
    await app.goTo(testDay.addDays(1));
    await app.tapText("Début : aujourd'hui");
    expect(tester.takeException(), isNull);
    await app.tapText('OK');
    expect(find.text("Début : aujourd'hui"), findsOneWidget);
  });

  testWidgets('commencée, elle garde son début', (tester) async {
    final app = await open(tester, [named('Moto', stop: now)]);
    await app.goTo(Day(2027, 4, 15));
    await app.tapText('Modifier la suspension');
    expect(find.text('Commencée le 10 avril'), findsOneWidget);
    expect(find.textContaining('Début :'), findsNothing);
    await pick(app, 'Reprise : 10 mai', '20');
    await app.tapText('Enregistrer');
    expect((await app.load()).projects.single.suspensions, [
      Suspension(testDay, Day(2027, 5, 20)),
    ]);
  });

  testWidgets('mettre en pause y met fin', (tester) async {
    final app = await open(tester, [named('Moto', stop: now)]);
    await app.tapText('Mettre en pause');
    expect(find.text('En pause'), findsOneWidget);
    expect(find.textContaining('Reprend le'), findsNothing);
    await app.tapText('Reprendre');
    expect(find.text('Cotiser'), findsOneWidget);
  });

  testWidgets('un projet suspendu garde sa place parmi les trois', (
    tester,
  ) async {
    final app = await open(tester, [
      named('Moto', stop: now),
      named('Études', month: 3),
      named('Voyage', month: 3),
    ]);
    await app.tapText('Nouveau projet');
    expect(find.text('Déjà 3 projets actifs'), findsOneWidget);
  });

  testWidgets('l\'accueil suit un autre projet pendant l\'arrêt', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      snapshot: budget([named('Moto', stop: now), named('Études', month: 3)]),
      size: const Size(360, 1400),
    );
    expect(find.text('Études'), findsOneWidget);
    expect(find.text('Moto'), findsNothing);
    await app.goTo(may);
    expect(find.text('Moto'), findsOneWidget);
    expect(find.text('Études'), findsNothing);
  });

  testWidgets('un revenu l\'oublie pendant l\'arrêt', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget([named('Moto', stop: now), named('Études', month: 3)]),
      size: const Size(360, 1400),
    );
    await app.tapText('Argent reçu');
    await app.fill('Montant reçu', '50000');
    await app.tapText('Continuer');
    expect(find.text('Études'), findsWidgets);
    expect(find.text('Moto'), findsNothing);
  });

  testWidgets('on ne déplace pas d\'argent vers lui', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget([named('Moto', stop: now)]),
      size: const Size(360, 1400),
    );
    await app.tapText('À répartir');
    await app.tapText('Vers');
    expect(find.text('Loisirs'), findsWidgets);
    expect(find.text('Moto'), findsNothing);
  });

  testWidgets('un défi réussi ne lui verse rien', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(
        [named('Moto', stop: now)],
        challenges: [
          StoredChallenge(
            Challenge(
              envelopeId: 'fun',
              week: Period(Day(2027, 3, 29), Day(2027, 4, 4)),
              reference: 9000,
              target: 7200,
            ),
            ChallengeState.active,
          ),
        ],
      ),
      size: const Size(360, 1400),
    );
    expect(find.textContaining('Verser'), findsNothing);
    await app.tapText('Fermer');
    expect(
      (await app.load()).journal.balance(const Pocket.project('moto')),
      20000,
    );
  });

  testWidgets('texte à 200 %', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: budget([named('Moto', stop: now)]),
      textScale: 2,
      size: const Size(360, 640),
    );
    await app.tap(find.byIcon(MilegoIcons.flag));
    await app.tapText('Modifier la suspension');
    expect(tester.takeException(), isNull);
  });
}
