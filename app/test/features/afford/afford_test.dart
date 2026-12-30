import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/features/afford/afford_view.dart';

import '../../support.dart';

const nb = '\u202F';

final fun = envelope('fun', name: 'Loisirs');
final rent = envelope(
  'rent',
  name: 'Loyer',
  position: 1,
  type: EnvelopeType.singlePayment,
);

BudgetSnapshot budget({
  int unallocated = 0,
  Map<Pocket, int> held = const {},
  Project? project,
  Reserve? reserve,
  Envelope? first,
  List<PostponedPurchase> postponed = const [],
}) => BudgetSnapshot(
  envelopes: [first ?? fun, rent],
  projects: [?project],
  reserves: [?reserve],
  journal: journalWith(unallocated: unallocated, held: held),
  postponed: postponed,
);

void main() {
  AffordAnswer ask(BudgetSnapshot s, int price, {Envelope? envelope}) =>
      affordAnswerOf(s, envelope ?? s.envelopes.first, price, testDay);

  group('réponses', () {
    test('oui, avec le rythme qui reste', () {
      final a = ask(budget(held: {fun.pocket: 28800}), 12000);
      expect(a.title, 'Oui');
      expect(a.lines, [
        "Il te restera 800${nb}F par jour dans Loisirs, jusqu'au 30.",
      ]);
      expect(a.canBuy, isTrue);
    });
    test('oui, paiement unique ou petit reste', () {
      final s = budget(held: {rent.pocket: 40000, fun.pocket: 1050});
      expect(ask(s, 35000, envelope: rent).lines, [
        'Il te restera 5${nb}000${nb}F dans Loyer.',
      ]);
      expect(ask(s, 1000).lines, ['Il te restera 50${nb}F dans Loisirs.']);
    });
    test('oui, avec un arbitrage', () {
      final a = ask(budget(unallocated: 9000, held: {fun.pocket: 3000}), 8000);
      expect(a.title, 'Oui, avec un arbitrage');
      expect(a.lines, ['5${nb}000${nb}F viennent de À répartir.']);
    });
    test('le projet recule', () {
      final p = project();
      final a = ask(budget(project: p, held: {p.pocket: 60000}), 12000);
      expect(a.title, 'Possible, mais ton projet recule de 12 jours');
      expect(a.lines, ['12${nb}000${nb}F viennent de ton projet.']);
    });
    test('projet en pause : pas de jours', () {
      final p = project().copyWith(status: ProjectStatus.paused);
      final a = ask(budget(project: p, held: {p.pocket: 60000}), 12000);
      expect(a.title, 'Possible, avec 12${nb}000${nb}F de ton projet');
    });
    test('pas maintenant, sans toucher aux réserves', () {
      final r = Reserve(
        id: 'r',
        name: 'Rentrée',
        target: 90000,
        due: Day(2027, 9, 1),
      );
      final a = ask(
        budget(reserve: r, held: {r.pocket: 50000, fun.pocket: 5000}),
        12000,
      );
      expect(a.title, 'Pas maintenant');
      expect(a.lines, ['Il manque 7${nb}000${nb}F.']);
      expect(a.canBuy, isFalse);
    });
    test('au-dessus de la semaine', () {
      final weekly = envelope(
        'fun',
        name: 'Loisirs',
        period: EnvelopePeriod.week,
        funding: FixedFunding(10000),
      );
      final s = budget(first: weekly, held: {weekly.pocket: 40000});
      expect(ask(s, 15000).title, 'Oui');
      expect(ask(s, 15000).lines, [
        'Tu dépasses de 5${nb}000${nb}F cette semaine.',
        'Les semaines suivantes seront réduites.',
      ]);
      expect(ask(s, 5000).lines.single, contains('par jour'));
    });
  });

  Future<TestApp> open(
    WidgetTester tester,
    BudgetSnapshot s, {
    double textScale = 1,
  }) => pumpApp(
    tester,
    snapshot: s,
    textScale: textScale,
    size: textScale > 1 ? const Size(360, 640) : const Size(360, 800),
  );

  Future<void> fill(TestApp app, String label, String text) async {
    final field = find.widgetWithText(TextField, label);
    await app.tester.ensureVisible(field);
    await app.tester.enterText(field, text);
    await app.tester.pumpAndSettle();
  }

  Future<void> askInApp(TestApp app, String price, {String? name}) async {
    await app.tapText("Je peux me l'offrir ?");
    await fill(app, 'Prix', price);
    if (name != null) await fill(app, 'Quoi ? (facultatif)', name);
    await app.tap(find.widgetWithText(ChoiceChip, 'Loisirs'));
  }

  testWidgets('acheter avec le projet, puis annuler', (tester) async {
    final p = project();
    final app = await open(
      tester,
      budget(
        project: p,
        unallocated: 1000,
        held: {p.pocket: 60000, fun.pocket: 2000},
      ),
    );
    await askInApp(app, '15000', name: 'Casque');
    expect(
      find.text('Possible, mais ton projet recule de 12 jours'),
      findsOneWidget,
    );
    await app.tapText("Enregistrer l'achat");
    var j = (await app.load()).journal;
    expect(j.balance(p.pocket), 48000);
    expect(j.total, 48000);
    await app.tapText('Annuler');
    j = (await app.load()).journal;
    expect(j.balance(p.pocket), 60000);
    expect(j.balance(fun.pocket), 2000);
    expect(j.balance(Pocket.unallocated), 1000);
  });

  testWidgets('la réponse a changé entre-temps', (tester) async {
    final app = await open(tester, budget(held: {fun.pocket: 20000}));
    await askInApp(app, '15000');
    await app.repository.record([
      movement(MovementKind.expense, 10000, from: fun.pocket, on: testDay),
    ]);
    await tester.tap(find.text("Enregistrer l'achat"));
    await tester.pumpAndSettle();
    expect(find.text('Pas maintenant'), findsOneWidget);
    expect(find.textContaining('a changé'), findsOneWidget);
    expect((await app.load()).journal.balance(fun.pocket), 10000);
  });

  testWidgets('toujours possible, mais aux frais du projet', (tester) async {
    final p = project();
    final app = await open(
      tester,
      budget(project: p, held: {fun.pocket: 20000, p.pocket: 60000}),
    );
    await askInApp(app, '15000');
    expect(find.text('Oui'), findsOneWidget);
    await app.repository.record([
      movement(MovementKind.expense, 10000, from: fun.pocket, on: testDay),
    ]);
    await tester.tap(find.text("Enregistrer l'achat"));
    await tester.pumpAndSettle();
    expect(find.textContaining('a changé'), findsOneWidget);
    expect(find.textContaining('ton projet recule'), findsOneWidget);
    expect((await app.load()).journal.balance(p.pocket), 60000);
  });

  testWidgets('au-dessus de la semaine : même message après', (tester) async {
    final weekly = envelope(
      'fun',
      name: 'Loisirs',
      period: EnvelopePeriod.week,
      funding: FixedFunding(10000),
    );
    final app = await open(
      tester,
      budget(first: weekly, held: {weekly.pocket: 40000}),
    );
    await askInApp(app, '15000');
    await app.tapText("Enregistrer l'achat");
    expect(
      find.text(
        'Loisirs : 5${nb}000${nb}F de plus que la semaine. '
        'Les semaines suivantes seront réduites.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('double appui, un seul achat', (tester) async {
    final app = await open(tester, budget(held: {fun.pocket: 20000}));
    await askInApp(app, '5000');
    await tester.tap(find.text("Enregistrer l'achat"));
    await tester.tap(find.text("Enregistrer l'achat"));
    await tester.pumpAndSettle();
    expect((await app.load()).journal.balance(fun.pocket), 15000);
  });

  testWidgets('y repenser, puis acheter', (tester) async {
    final app = await open(tester, budget(held: {fun.pocket: 20000}));
    await askInApp(app, '5000', name: 'Casque');
    await app.tapText('Y repenser');
    expect((await app.load()).journal.balance(fun.pocket), 20000);
    await app.goTo(testDay.addDays(1));
    expect(find.text('Toujours envie de Casque ?'), findsNothing);
    await app.goTo(testDay.addDays(2));
    expect(find.text('Toujours envie de Casque ?'), findsOneWidget);
    await app.tapText('Voir');
    expect(find.text('Oui'), findsOneWidget);
    await app.tapText("Enregistrer l'achat");
    expect(find.text('Toujours envie de Casque ?'), findsNothing);
    var s = await app.load();
    expect(s.journal.balance(fun.pocket), 15000);
    expect(s.journal.movements.last.note, 'Casque');
    await app.tapText('Annuler');
    s = await app.load();
    expect(s.postponed.single.name, 'Casque');
    expect(s.journal.balance(fun.pocket), 20000);
  });

  PostponedPurchase waiting(String envelopeId) => PostponedPurchase(
    id: 'w',
    price: 5000,
    envelopeId: envelopeId,
    remindOn: testDay,
  );

  testWidgets('laisser tomber', (tester) async {
    final app = await open(tester, budget(postponed: [waiting('fun')]));
    expect(
      find.text('Toujours envie de ton achat de 5${nb}000${nb}F ?'),
      findsOneWidget,
    );
    await app.tapText('Laisser tomber');
    expect((await app.load()).postponed, isEmpty);
    await app.tapText('Annuler');
    expect((await app.load()).postponed, hasLength(1));
  });

  testWidgets('enveloppe archivée : en choisir une autre', (tester) async {
    final app = await open(
      tester,
      budget(held: {fun.pocket: 9000}, postponed: [waiting('gone')]),
    );
    await app.tapText('Voir');
    expect(isEnabled(tester, "Enregistrer l'achat"), isFalse);
    await app.tap(find.widgetWithText(ChoiceChip, 'Loisirs'));
    expect(isEnabled(tester, "Enregistrer l'achat"), isTrue);
  });

  testWidgets('tout tient à 200 %', (tester) async {
    final p = project();
    final app = await open(
      tester,
      budget(
        project: p,
        held: {p.pocket: 60000, fun.pocket: 100},
        postponed: [waiting('fun')],
      ),
      textScale: 2,
    );
    await askInApp(app, '15000', name: 'Un casque intégral');
    expect(find.textContaining('recule'), findsOneWidget);
  });
}
