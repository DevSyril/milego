import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/features/coach/advice_view.dart';

import '../../support.dart';

const nb = '\u202F';

final fun = envelope('fun', name: 'Loisirs');
final school = Reserve(
  id: 'school',
  name: 'Rentrée',
  target: 90000,
  due: Day(2027, 9, 15),
);

Movement spent(int amount, Day on, {Envelope? from}) =>
    movement(MovementKind.expense, amount, from: (from ?? fun).pocket, on: on);

/// 4 000 F a week in March, then [last] in the week before [testDay].
List<Movement> march({int last = 7000, Envelope? from}) => [
  for (final day in [3, 10, 17, 24]) spent(4000, Day(2027, 3, day), from: from),
  spent(last, Day(2027, 3, 31), from: from),
];

final challenge = Challenge(
  envelopeId: 'fun',
  week: Period(Day(2027, 4, 5), Day(2027, 4, 11)),
  reference: 5000,
  target: 4000,
);

BudgetSnapshot budget({
  int held = 100000,
  int unallocated = 0,
  Project? project,
  Reserve? reserve,
  List<Movement> then = const [],
  Challenge? active,
  Map<String, Day> refused = const {},
  Envelope? only,
}) => BudgetSnapshot(
  envelopes: [only ?? fun],
  projects: [?project],
  reserves: [?reserve],
  refusedAdvice: refused,
  challenges: [
    if (active != null) StoredChallenge(active, ChallengeState.active),
  ],
  journal: journalWith(
    unallocated: unallocated,
    held: {if (held > 0) (only ?? fun).pocket: held},
    then: then,
  ),
);

void main() {
  test('un texte et une action par règle', () {
    final s = budget(project: project(), reserve: school, held: 18000);
    (String, String) view(AdviceRule rule, String target, int amount) {
      final v = adviceViewOf(s, Advice(rule, target, amount), testDay);
      return (v.text, v.actionLabel);
    }

    expect(view(AdviceRule.lateReserve, 'school', 15000), (
      'Il manque 15${nb}000${nb}F pour Rentrée ce mois-ci.',
      'Compléter',
    ));
    expect(view(AdviceRule.fastEnvelope, 'fun', 800), (
      "Loisirs part vite. 800${nb}F par jour suffisent jusqu'au 30.",
      "Voir l'enveloppe",
    ));
    expect(view(AdviceRule.stalledProject, 'moto', 0), (
      'Moto attend ta prochaine cotisation.',
      'Cotiser',
    ));
    expect(view(AdviceRule.unusualRise, 'fun', 3000), (
      "3${nb}000${nb}F de plus que d'habitude en Loisirs la semaine dernière.",
      'Lancer un défi',
    ));
    expect(view(AdviceRule.smallExpenses, 'fun', 9000), (
      'Beaucoup de petites dépenses en Loisirs : 9${nb}000${nb}F en '
          '3 semaines.',
      'Lancer un défi',
    ));
    expect(view(AdviceRule.likelyLeftover, 'fun', 4000), (
      'Il restera sans doute 4${nb}000${nb}F dans Loisirs.',
      'Verser au projet',
    ));
  });

  test('une enveloppe presque vide ne promet pas un rythme de 0 F', () {
    AdviceView view(int held) => adviceViewOf(
      budget(held: held),
      const Advice(AdviceRule.fastEnvelope, 'fun', 0),
      testDay,
    );
    expect(view(500).text, "Loisirs part vite. Il y reste 500${nb}F.");
    expect(view(0).text, 'Loisirs est vide pour cette période.');
  });

  test('une enveloppe essentielle n\'est jamais à réduire', () {
    final food = envelope('food', name: 'Alimentation', essential: true);
    final s = budget(
      only: food,
      then: march(from: food),
    );
    expect(todaysAdvice(s, testDay), isNull);
  });

  Future<TestApp> open(
    WidgetTester tester,
    BudgetSnapshot s, {
    Day? today,
    double textScale = 1,
  }) => pumpApp(
    tester,
    snapshot: s,
    today: today,
    textScale: textScale,
    size: textScale > 1 ? const Size(360, 640) : const Size(360, 1000),
  );

  const rise =
      "3${nb}000${nb}F de plus que d'habitude en Loisirs la semaine dernière.";

  testWidgets('un seul conseil, le plus prioritaire', (tester) async {
    final p = project(createdOn: Day(2027, 1, 1));
    final app = await open(tester, budget(then: march(), project: p));
    expect(find.text('Moto attend ta prochaine cotisation.'), findsOneWidget);
    expect(find.text(rise), findsNothing);
    expect(find.text('Ajuster'), findsOneWidget);
    final s = await app.load();
    expect(s.settings.shownOn, testDay);
    expect(s.settings.shown!.rule, AdviceRule.stalledProject);
  });

  testWidgets('un conseil résolu n\'est pas remplacé avant demain', (
    tester,
  ) async {
    final p = project(createdOn: Day(2027, 1, 1));
    final app = await open(
      tester,
      budget(then: march(), project: p, unallocated: 9000),
    );
    await app.tapText('Cotiser');
    await tester.enterText(find.widgetWithText(TextField, 'Montant'), '5000');
    await tester.pumpAndSettle();
    await app.tapText('Déplacer');
    expect(find.textContaining('attend ta prochaine'), findsNothing);
    expect(find.text(rise), findsNothing);
    await app.goTo(testDay.addDays(1));
    expect(find.text(rise), findsOneWidget);
  });

  testWidgets('refuser cache le conseil 14 jours', (tester) async {
    final p = project(createdOn: Day(2027, 1, 1));
    const text = 'Moto attend ta prochaine cotisation.';
    final app = await open(tester, budget(project: p));
    await app.tapText('Pas maintenant');
    expect(find.text(text), findsNothing);
    await app.goTo(testDay.addDays(13));
    expect(find.text(text), findsNothing);
    await app.goTo(testDay.addDays(14));
    expect(find.text(text), findsOneWidget);
  });

  testWidgets('compléter une réserve avec ce qui est à répartir', (
    tester,
  ) async {
    final app = await open(
      tester,
      budget(reserve: school, unallocated: 6000),
      today: Day(2027, 4, 25),
    );
    await app.tapText('Compléter');
    expect(find.text('6${nb}000'), findsOneWidget);
    await app.tapText('Déplacer');
    expect((await app.load()).journal.balance(school.pocket), 6000);
  });

  testWidgets('accepter un défi un mercredi', (tester) async {
    final wednesday = Day(2027, 4, 7);
    final app = await open(tester, budget(then: march()), today: wednesday);
    await app.tapText('Lancer un défi');
    // (4 000 × 3 + 7 000) ÷ 4, then 20 % less.
    expect(find.textContaining('4${nb}750${nb}F'), findsOneWidget);
    expect(find.textContaining('3${nb}800${nb}F'), findsOneWidget);
    await app.tapText("J'accepte");
    final c = (await app.load()).activeChallenge!;
    expect(c.week.start, Day(2027, 4, 12));
    expect(find.textContaining('12 avril'), findsOneWidget);
    expect(find.text(rise), findsNothing);
  });

  group('défi en cours', () {
    for (final (amount, text) in [
      (2000, 'Encore 2${nb}000${nb}F possibles.'),
      (4500, "Objectif dépassé, l'économie peut encore compter."),
      (5000, 'Cette semaine ressemble aux autres. Tu pourras réessayer.'),
    ]) {
      testWidgets('$amount F dépensés', (tester) async {
        await open(
          tester,
          budget(active: challenge, then: [spent(amount, Day(2027, 4, 6))]),
        );
        expect(
          find.textContaining("sur 4${nb}000${nb}F, jusqu'à dimanche"),
          findsOneWidget,
        );
        expect(find.text(text), findsOneWidget);
      });
    }
  });

  group('bilan', () {
    final monday = Day(2027, 4, 12);
    BudgetSnapshot over(int amount, {int held = 50000, Project? project}) =>
        budget(
          held: held + amount,
          active: challenge,
          project: project,
          then: [spent(amount, Day(2027, 4, 6))],
        );

    testWidgets('verser, une seule fois', (tester) async {
      final p = project(createdOn: Day(2027, 4, 1));
      final app = await open(tester, over(3500, project: p), today: monday);
      expect(find.text('1${nb}500${nb}F économisés'), findsOneWidget);
      expect(find.text("Ton projet avance d'un jour"), findsOneWidget);
      final button = find.text('Verser 1${nb}500${nb}F au projet');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      final s = await app.load();
      expect(s.journal.balance(p.pocket), 1500);
      expect(s.challenges.single.state, ChallengeState.settled);
      expect(find.textContaining('économisés'), findsNothing);
    });

    testWidgets('annuler le versement rend aussi le bilan', (tester) async {
      final p = project(createdOn: Day(2027, 4, 1));
      final app = await open(tester, over(3500, project: p), today: monday);
      await app.tapText('Verser 1${nb}500${nb}F au projet');
      await app.tapText('Annuler');
      final s = await app.load();
      expect(s.journal.balance(p.pocket), 0);
      expect(s.activeChallenge, isNotNull);
      expect(find.text('1${nb}500${nb}F économisés'), findsOneWidget);
    });

    testWidgets('trois semaines plus tard, enveloppe presque vide', (
      tester,
    ) async {
      final p = project(createdOn: Day(2027, 4, 1));
      final app = await open(
        tester,
        over(3500, held: 1000, project: p),
        today: Day(2027, 4, 30),
      );
      await app.tapText('Verser 1${nb}000${nb}F au projet');
      expect((await app.load()).journal.balance(p.pocket), 1000);
    });

    testWidgets('garder ne déplace rien', (tester) async {
      final p = project(createdOn: Day(2027, 4, 1));
      final app = await open(tester, over(3500, project: p), today: monday);
      await app.tapText('Garder');
      final s = await app.load();
      expect(s.journal.balance(p.pocket), 0);
      expect(s.challenges.single.state, ChallengeState.settled);
    });

    for (final (leftover, where) in [
      (Leftover.toProject, 'dans ton projet'),
      (Leftover.toUnallocated, 'dans À répartir'),
    ]) {
      testWidgets('déjà passé $where à la clôture', (tester) async {
        final weekly = envelope(
          'fun',
          name: 'Loisirs',
          period: EnvelopePeriod.week,
          funding: FixedFunding(5000),
          leftover: leftover,
        );
        final p = project(createdOn: Day(2027, 4, 1));
        final s = BudgetSnapshot(
          envelopes: [weekly],
          projects: [p],
          challenges: [StoredChallenge(challenge, ChallengeState.active)],
          settings: BudgetSettings(closedThrough: Day(2027, 4, 4)),
          journal: journalWith(
            held: {weekly.pocket: 20000},
            then: [spent(3500, Day(2027, 4, 6))],
          ),
        );
        final app = await open(tester, s, today: monday);
        expect((await app.load()).journal.balance(weekly.pocket), 15000);
        expect(find.textContaining('déjà passé $where'), findsOneWidget);
        expect(find.textContaining('Verser'), findsNothing);
        await app.tapText('Fermer');
        expect((await app.load()).journal.balance(weekly.pocket), 15000);
      });
    }

    testWidgets('sans projet ou sans économie', (tester) async {
      var app = await open(tester, over(3500), today: monday);
      expect(find.textContaining('Verser'), findsNothing);
      await app.tapText('Fermer');
      expect((await app.load()).activeChallenge, isNull);
      await tester.pumpWidget(const SizedBox());

      app = await open(
        tester,
        over(6000, project: project(createdOn: Day(2027, 4, 1))),
        today: monday,
      );
      expect(find.text("Pas d'économie cette fois"), findsOneWidget);
      await app.tapText('Fermer');
      expect((await app.load()).activeChallenge, isNull);
    });
  });

  testWidgets('tout tient à 200 %', (tester) async {
    final app = await open(
      tester,
      budget(then: march()),
      textScale: 2,
      today: Day(2027, 4, 7),
    );
    await app.tapText('Lancer un défi');
    await app.tapText("J'accepte");
    await app.goTo(Day(2027, 4, 19));
    await app.tapText('Fermer');
    expect((await app.load()).activeChallenge, isNull);
  });
}
