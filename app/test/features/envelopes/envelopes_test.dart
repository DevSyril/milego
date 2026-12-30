import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';

import '../../support.dart';

const nb = '\u202F';

void main() {
  final food = envelope(
    'food',
    name: 'Alimentation',
    funding: PercentFunding(50),
  );
  final taxi = envelope('taxi', name: 'Transport', position: 1);
  final fun = envelope(
    'fun',
    name: 'Loisirs',
    position: 2,
    funding: PercentFunding(30),
  );

  Future<TestApp> open(
    WidgetTester tester, {
    int unallocated = 0,
    Map<Pocket, int> held = const {},
    List<Movement> then = const [],
    Project? project,
    double textScale = 1,
  }) async {
    final app = await pumpApp(
      tester,
      textScale: textScale,
      snapshot: BudgetSnapshot(
        envelopes: [food, taxi, fun],
        projects: [?project],
        journal: journalWith(unallocated: unallocated, held: held, then: then),
      ),
    );
    await app.tap(find.byIcon(MilegoIcons.mail));
    return app;
  }

  Future<void> fill(TestApp app, String label, String text) async {
    final field = find.widgetWithText(TextField, label);
    await app.tester.ensureVisible(field);
    await app.tester.enterText(field, text);
    await app.tester.pumpAndSettle();
  }

  testWidgets('créer une enveloppe', (tester) async {
    final app = await open(tester);
    await app.tapText('Nouvelle enveloppe');
    await fill(app, 'Nom', 'Cadeaux');
    await fill(app, 'Montant par mois', '10000');
    await app.tapText('Enregistrer');
    final e = (await app.load()).envelopes.last;
    expect(e.name, 'Cadeaux');
    expect((e.funding as FixedFunding).amount, 10000);
    expect(find.text('Cadeaux'), findsOneWidget);
  });

  testWidgets('passer en hebdomadaire change le libellé', (tester) async {
    final app = await open(tester);
    await app.tapText('Transport');
    await app.tapText('Modifier');
    await app.tapText("Plus d'options");
    await app.tapText('Par semaine');
    await fill(app, 'Montant par semaine', '5000');
    await app.tapText('Enregistrer');
    final e = (await app.load()).envelopes[1];
    expect(e.period, EnvelopePeriod.week);
    expect((e.funding as FixedFunding).amount, 5000);
    expect(e.createdOn, taxi.createdOn);
  });

  testWidgets('les pourcentages ne dépassent pas 100 %', (tester) async {
    final app = await open(tester);
    await app.tapText('Transport');
    await app.tapText('Modifier');
    await app.tapText("Plus d'options");
    await app.tapText('En pourcentage du revenu');
    await fill(app, 'Pourcentage', '30');
    expect(find.text('Il reste 20 % à attribuer'), findsOneWidget);
    expect(isEnabled(tester, 'Enregistrer'), isFalse);
    await fill(app, 'Pourcentage', '20');
    await app.tapText('Enregistrer');
    final e = (await app.load()).envelopes[1];
    expect((e.funding as PercentFunding).percent, 20);
  });

  testWidgets('archiver vide d\'abord l\'enveloppe', (tester) async {
    final app = await open(tester, held: {fun.pocket: 500});
    await app.repository.saveChallenge(
      Challenge(
        envelopeId: 'fun',
        week: weekOf(testDay),
        reference: 1000,
        target: 800,
      ),
      ChallengeState.active,
    );
    await app.tapText('Loisirs');
    await app.tapText('Archiver');
    await app.tapText('Déplacer 500${nb}F');
    await app.tapText('Déplacer');
    final s = await app.load();
    expect(s.archivedEnvelopes.single.id, 'fun');
    expect(s.activeChallenge, isNull);
    expect(s.journal.balance(Pocket.unallocated), 500);
    expect(find.text('Loisirs'), findsNothing);
  });

  testWidgets('prendre dans le projet annonce le retard', (tester) async {
    final p = project();
    final app = await open(tester, project: p, held: {p.pocket: 60000});
    await app.tapText('Alimentation');
    await app.tapText("Ajouter de l'argent");
    await fill(app, 'Montant', '2000');
    expect(find.text('Ton projet recule de 2 jours'), findsOneWidget);
    await app.tapText('Déplacer');
    expect((await app.load()).journal.balance(food.pocket), 2000);
  });

  testWidgets('remettre plus que le retrait', (tester) async {
    final p = project();
    final app = await open(
      tester,
      project: p,
      unallocated: 5000,
      held: {p.pocket: 60000},
      then: [
        movement(
          MovementKind.transfer,
          2000,
          from: p.pocket,
          to: Pocket.unallocated,
          on: Day(2027, 4, 5),
        ),
      ],
    );
    await app.tap(find.byIcon(MilegoIcons.house));
    await app.tapText('À répartir');
    await app.tap(find.byType(DropdownButtonFormField<Pocket>).last);
    await app.tap(find.text('Moto').last);
    await fill(app, 'Montant', '3000');
    await app.tapText('Déplacer');
    expect(find.text('Est-ce un remboursement ?'), findsOneWidget);
    await app.tapText('Oui');
    final moved = (await app.load()).journal.movements.reversed.take(2);
    expect(moved.map((m) => (m.amount, m.isRepayment)), [
      (1000, false),
      (2000, true),
    ]);
  });

  testWidgets('trop demander est refusé avec le montant disponible', (
    tester,
  ) async {
    final app = await open(tester, held: {fun.pocket: 500});
    await app.tapText('Loisirs');
    await app.tapText("Déplacer de l'argent");
    await fill(app, 'Montant', '501');
    expect(find.text('Il y a 500${nb}F dans Loisirs'), findsOneWidget);
    expect(isEnabled(tester, 'Déplacer'), isFalse);
  });

  testWidgets('texte à 200 %', (tester) async {
    final app = await open(tester, held: {fun.pocket: 500}, textScale: 2);
    await app.tapText('Loisirs');
    await app.tapText('Modifier');
    await app.tapText("Plus d'options");
    await app.tapText('Enregistrer');
    await app.tapText("Déplacer de l'argent");
    await fill(app, 'Montant', '100');
    await app.tapText('Déplacer');
    expect((await app.load()).journal.balance(fun.pocket), 400);
  });

  testWidgets('prendre l\'argent du mois suivant est signalé', (tester) async {
    final app = await pumpApp(
      tester,
      today: Day(2027, 4, 30),
      snapshot: BudgetSnapshot(
        envelopes: [fun],
        journal: Journal([
          movement(MovementKind.opening, 40000, to: Pocket.unallocated),
          Movement(
            id: 'may',
            kind: MovementKind.allocation,
            date: Day(2027, 4, 29),
            fundsFrom: Day(2027, 5, 1),
            amount: 40000,
            from: Pocket.unallocated,
            to: fun.pocket,
          ),
        ]),
      ),
    );
    await app.tapText('Loisirs');
    await app.tapText("Déplacer de l'argent");
    await fill(app, 'Montant', '15000');
    expect(
      find.text('Dont 15${nb}000${nb}F prévus pour le mois suivant'),
      findsOneWidget,
    );
  });

  testWidgets('changer de période efface le montant', (tester) async {
    final app = await open(tester);
    await app.tapText('Nouvelle enveloppe');
    await fill(app, 'Nom', 'Zem');
    await fill(app, 'Montant par mois', '40000');
    await app.tapText("Plus d'options");
    await app.tapText('Par semaine');
    expect(find.text('40${nb}000'), findsNothing);
    await app.tapText('Enregistrer');
    expect((await app.load()).envelopes.last.funding, isA<NoFunding>());
  });

  testWidgets('une enveloppe couverte demande encore à être archivée', (
    tester,
  ) async {
    final app = await open(
      tester,
      unallocated: 5000,
      then: [
        movement(MovementKind.expense, 500, from: fun.pocket, on: testDay),
      ],
    );
    await app.tapText('Loisirs');
    await app.tapText('Archiver');
    await app.tapText('Prendre 500${nb}F');
    expect(find.text('Archiver Loisirs ?'), findsOneWidget);
    expect((await app.load()).archivedEnvelopes, isEmpty);
    await app.tapText("Archiver l'enveloppe");
    expect((await app.load()).archivedEnvelopes.single.id, 'fun');
  });

  testWidgets('un archivage interrompu dit pourquoi', (tester) async {
    final app = await open(tester, held: {fun.pocket: 500});
    await app.tapText('Loisirs');
    await app.tapText('Archiver');
    await app.tapText('Déplacer 500${nb}F');
    await fill(app, 'Montant', '300');
    await app.tapText('Déplacer');
    expect(
      find.text("Il reste 200${nb}F dans Loisirs, elle n'est pas archivée."),
      findsOneWidget,
    );
    await app.tapText('Annuler');
    expect((await app.load()).journal.balance(fun.pocket), 500);
  });
}
