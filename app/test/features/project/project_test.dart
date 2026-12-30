import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/features/history/history_view.dart';
import 'package:milego/features/project/project_view.dart';

import '../../support.dart';

const nb = '\u202F';

BudgetSnapshot budget(
  Project? p, {
  int saved = 0,
  int unallocated = 0,
  List<Movement> then = const [],
}) => BudgetSnapshot(
  envelopes: [envelope('fun', name: 'Loisirs')],
  projects: [?p],
  journal: journalWith(
    unallocated: unallocated,
    held: {if (p != null && saved > 0) p.pocket: saved},
    then: then,
  ),
);

void main() {
  Future<TestApp> open(
    WidgetTester tester,
    BudgetSnapshot s, {
    double textScale = 1,
    Day? today,
  }) async {
    final app = await pumpApp(
      tester,
      snapshot: s,
      textScale: textScale,
      today: today,
      size: textScale > 1 ? const Size(360, 640) : const Size(360, 1100),
    );
    await app.tap(find.byIcon(MilegoIcons.flag));
    return app;
  }

  Future<void> fill(TestApp app, String label, String text) async {
    final field = find.widgetWithText(TextField, label).last;
    await app.tester.ensureVisible(field);
    await app.tester.enterText(field, text);
    await app.tester.pumpAndSettle();
  }

  test('les paliers suivent le rythme du projet', () {
    final p = project().copyWith(
      milestones: [Milestone('Casque', 30000), Milestone('Permis', 100000)],
    );
    final view = projectViewOf(budget(p, saved: 40000), testDay)!;
    final [done, next] = view.milestones;
    expect((done.isReached, done.arrival), (true, null));
    expect((next.isReached, next.arrival), (false, testDay.addDays(60)));
    expect(view.remaining, 460000);
    expect(
      view.rateText,
      '1${nb}000${nb}F par jour, selon ta cotisation prévue',
    );
  });

  test('les dix derniers mouvements, retraits en négatif', () {
    final p = project();
    final view = projectViewOf(
      budget(
        p,
        saved: 40000,
        then: [
          for (var i = 0; i < 11; i++)
            movement(
              MovementKind.transfer,
              100 + i,
              from: p.pocket,
              to: Pocket.unallocated,
              on: Day(2027, 4, 5),
            ),
        ],
      ),
      testDay,
    )!;
    expect(view.recent.map((c) => c.amount), [
      for (var i = 10; i > 0; i--) -(100 + i),
    ]);
  });

  test('un projet fini garde ses opérations dans l\'historique', () {
    final p = project().copyWith(status: ProjectStatus.completed);
    final s = budget(
      p,
      saved: 500,
      then: [movement(MovementKind.expense, 500, from: p.pocket, id: 'end')],
    );
    final end = historyOf(s).firstWhere((e) => e.operationId == 'end');
    expect(end.removable, isFalse);
  });

  testWidgets('cotiser annonce les jours gagnés', (tester) async {
    final p = project();
    final app = await open(tester, budget(p, unallocated: 20000));
    await app.tapText('Cotiser');
    await fill(app, 'Montant', '12000');
    expect(find.text('Ton projet avance de 12 jours'), findsOneWidget);
    await app.tapText('Déplacer');
    expect((await app.load()).journal.balance(p.pocket), 12000);
  });

  testWidgets('un remboursement n\'annonce pas de gain', (tester) async {
    final p = project();
    final app = await open(
      tester,
      budget(
        p,
        saved: 20000,
        unallocated: 20000,
        then: [
          movement(
            MovementKind.transfer,
            5000,
            from: p.pocket,
            to: Pocket.unallocated,
            on: Day(2027, 4, 5),
          ),
        ],
      ),
    );
    await app.tapText('Cotiser');
    await fill(app, 'Montant', '5000');
    expect(find.textContaining('avance'), findsNothing);
  });

  testWidgets('ajouter des paliers, cinq au plus', (tester) async {
    final app = await open(tester, budget(project()));
    await app.tapText('Ajuster le projet');
    for (var i = 1; i <= 5; i++) {
      await app.tapText('Ajouter un palier');
      await fill(app, 'Nom du palier', 'P$i');
      await fill(app, 'Montant du palier', '${600 - i * 100}000');
    }
    expect(find.text('Ajouter un palier'), findsNothing);
    expect(
      find.text("Moins que l'objectif : 500${nb}000${nb}F"),
      findsOneWidget,
    );
    expect(isEnabled(tester, 'Enregistrer'), isFalse);
    final first = find.widgetWithText(TextField, 'Montant du palier').first;
    await tester.ensureVisible(first);
    await tester.enterText(first, '100000');
    await tester.pumpAndSettle();
    expect(find.text('Un autre palier a ce montant'), findsWidgets);
    await tester.enterText(first, '450000');
    await tester.pumpAndSettle();
    await app.tapText('Enregistrer');
    expect(
      [
        for (final m in (await app.load()).activeProject!.milestones)
          (m.name, m.amount),
      ],
      [
        ('P5', 100000),
        ('P4', 200000),
        ('P3', 300000),
        ('P2', 400000),
        ('P1', 450000),
      ],
    );
  });

  testWidgets('ajuster la cotisation change aussi la répartition', (
    tester,
  ) async {
    final app = await open(tester, budget(project()));
    await app.tapText('Ajuster le projet');
    await fill(app, 'Cotisation par mois', '60000');
    await app.tapText('Enregistrer');
    final p = (await app.load()).activeProject!;
    expect(p.plannedMonthly, 60000);
    expect((p.funding as FixedFunding).amount, 60000);
    expect(p.createdOn, Day(2027, 3, 10));
  });

  testWidgets('pause, puis reprise 40 jours plus tard', (tester) async {
    final app = await open(tester, budget(project()));
    await app.tapText('Mettre en pause');
    expect(find.text('En pause'), findsOneWidget);
    expect(find.text('Cotiser'), findsNothing);
    final later = testDay.addDays(40);
    await app.goTo(later);
    await app.tapText('Reprendre');
    expect(find.text('Arrivée estimée'), findsOneWidget);
    expect((await app.load()).activeProject!.resumedOn, later);
  });

  testWidgets('terminer, puis annuler', (tester) async {
    final p = project(target: 50000);
    final app = await open(tester, budget(p, saved: 60000));
    expect(find.text('Objectif atteint'), findsOneWidget);
    await app.tapText('Terminer le projet');
    await fill(app, 'Prix payé', '70000');
    expect(find.text('Il y a 60${nb}000${nb}F dans Moto'), findsOneWidget);
    expect(isEnabled(tester, 'Terminer'), isFalse);
    await fill(app, 'Prix payé', '45000');
    expect(
      find.text('15${nb}000${nb}F reviendront dans À répartir.'),
      findsOneWidget,
    );
    await app.tapText('Terminer');
    var s = await app.load();
    expect(s.journal.balance(Pocket.unallocated), 15000);
    expect(s.projects.single.status, ProjectStatus.completed);
    expect(find.text('Créer un projet'), findsOneWidget);
    await app.tapText('Annuler');
    s = await app.load();
    expect(s.activeProject, isNotNull);
    expect(s.journal.balance(p.pocket), 60000);
  });

  testWidgets('archiver déplace d\'abord l\'argent', (tester) async {
    final app = await open(tester, budget(project(), saved: 3000));
    await app.tapText('Archiver');
    await app.tapText('Déplacer 3${nb}000${nb}F');
    await app.tapText('Déplacer');
    expect((await app.load()).projects.single.status, ProjectStatus.archived);
    expect(find.text('Créer un projet'), findsOneWidget);
  });

  testWidgets('annuler l\'archivage rend le projet et son argent', (
    tester,
  ) async {
    final p = project();
    final app = await open(tester, budget(p, saved: 3000));
    await app.tapText('Archiver');
    await app.tapText('Déplacer 3${nb}000${nb}F');
    await app.tapText('Déplacer');
    expect(find.text('Créer un projet'), findsOneWidget);
    await app.tapText('Annuler');
    final s = await app.load();
    expect(s.activeProject, isNotNull);
    expect(s.journal.balance(p.pocket), 3000);
  });

  testWidgets('retirer, archiver vide, puis annuler', (tester) async {
    final p = project();
    final app = await open(tester, budget(p, saved: 3000));
    // Tall enough for the undo message not to cover the buttons.
    tester.view.physicalSize = const Size(360, 1600);
    await tester.pumpAndSettle();
    await app.tapText("Retirer de l'argent");
    await fill(app, 'Montant', '3000');
    await app.tapText('Déplacer');
    await app.tapText('Archiver');
    await app.tapText('Archiver le projet');
    await app.tapText('Annuler');
    final s = await app.load();
    expect(s.activeProject, isNotNull);
    expect(s.journal.balance(p.pocket), 0);
  });

  testWidgets('sans cotisation prévue, une invitation', (tester) async {
    final p = project(monthly: 0, createdOn: testDay);
    await open(tester, budget(p));
    expect(
      find.text("Indique une cotisation pour voir ta date d'arrivée"),
      findsOneWidget,
    );
    expect(find.text("Projet à l'arrêt"), findsNothing);
  });

  testWidgets('la carte de l\'accueil ouvre le projet', (tester) async {
    final app = await pumpApp(tester, snapshot: budget(project()));
    await app.tapText('Moto');
    expect(find.text('Cotiser'), findsOneWidget);
  });

  testWidgets('tout tient à 200 %', (tester) async {
    final p = project().copyWith(
      milestones: [
        for (var i = 1; i <= 5; i++) Milestone('Un palier numéro $i', i * 1000),
      ],
    );
    final app = await open(
      tester,
      budget(p, saved: 2500, unallocated: 900),
      textScale: 2,
    );
    await app.tapText('Ajuster le projet');
    await app.back();
    await app.tapText('Terminer le projet');
    await app.back();
    expect(find.text('Cotiser'), findsOneWidget);
  });

  testWidgets('terminer un projet plus cher que prévu', (tester) async {
    final p = project(target: 60000);
    final app = await open(tester, budget(p, saved: 60000, unallocated: 15000));
    await app.tapText('Terminer le projet');
    await fill(app, 'Prix payé', '70000');
    await app.tapText('Compléter le projet');
    expect(find.text('10${nb}000'), findsOneWidget);
    await app.tapText('Déplacer');
    await app.tapText('Terminer');
    final s = await app.load();
    expect(s.journal.total, 5000);
    expect(s.projects.single.status, ProjectStatus.completed);
  });

  testWidgets('double appui sur Terminer', (tester) async {
    final app = await open(tester, budget(project(), saved: 60000));
    await app.tapText('Terminer le projet');
    await tester.tap(find.text('Terminer'));
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();
    expect((await app.load()).journal.total, 0);
  });

  testWidgets('sans cotisation prévue, le coach se tait', (tester) async {
    final p = project(monthly: 0, createdOn: testDay);
    await pumpApp(tester, snapshot: budget(p));
    expect(find.textContaining('attend ta prochaine'), findsNothing);
  });
}
