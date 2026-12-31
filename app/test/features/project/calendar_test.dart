import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/features/project/calendar_view.dart';

import '../../support.dart';

const nb = '\u202F';

void main() {
  const pocket = Pocket.project('moto');
  Project p({
    int planned = 30000,
    List<Suspension> stops = const [],
    List<Milestone> milestones = const [],
    int target = 100000,
  }) => Project(
    id: 'moto',
    name: 'Moto',
    target: target,
    plannedMonthly: planned,
    createdOn: Day(2027, 3, 20),
    suspensions: stops,
    milestones: milestones,
  );
  Movement put(int amount, Day on, {bool isRepayment = false}) => Movement(
    id: 'p$on$amount',
    kind: MovementKind.transfer,
    date: on,
    amount: amount,
    from: Pocket.unallocated,
    to: pocket,
    isRepayment: isRepayment,
  );
  Movement take(int amount, Day on) => movement(
    MovementKind.transfer,
    amount,
    from: pocket,
    to: Pocket.unallocated,
    on: on,
  );
  Day april(int day) => Day(2027, 4, day);

  BudgetSnapshot budget(Project project, List<Movement> moves) =>
      BudgetSnapshot(
        envelopes: [envelope('fun', name: 'Loisirs')],
        projects: [project],
        journal: journalWith(unallocated: 90000, then: moves),
      );
  ProjectCalendarView view(Project project, List<Movement> moves) =>
      calendarViewOf(budget(project, moves), project, testDay);
  Map<Day, List<CalendarMark>> marks(ProjectCalendarView v) => {
    for (final MapEntry(key: day, value: events) in v.events.entries)
      day: [for (final e in events) e.mark],
  };
  Day? dayOf(ProjectCalendarView v, CalendarMark mark) =>
      marks(v).entries.where((e) => e.value.contains(mark)).firstOrNull?.key;

  group('événements', () {
    test('un par mouvement, au bon jour', () {
      final v = view(p(), [
        put(5000, april(5)),
        put(2000, april(5)),
        take(1000, april(6)),
        put(1000, april(7), isRepayment: true),
      ]);
      expect(marks(v)[april(5)], [
        CalendarMark.contribution,
        CalendarMark.contribution,
      ]);
      expect([for (final e in v.events[april(5)]!) e.amount], [5000, 2000]);
      expect(v.events[april(6)]!.single.mark, CalendarMark.withdrawal);
      expect(v.events[april(6)]!.single.amount, -1000);
      expect(v.events[april(7)]!.single.text, 'Argent remis');
      expect(dayOf(v, CalendarMark.created), Day(2027, 3, 20));
    });

    test('un palier est atteint le jour où il est franchi', () {
      final helmet = p(milestones: [Milestone('Casque', 30000)]);
      final first = [put(20000, april(1)), put(15000, april(5))];
      expect(
        dayOf(view(helmet, first), CalendarMark.milestoneReached),
        april(5),
      );

      final below = view(helmet, [...first, take(10000, april(6))]);
      expect(dayOf(below, CalendarMark.milestoneReached), isNull);
      expect(dayOf(below, CalendarMark.milestoneExpected), testDay.addDays(5));

      final again = view(helmet, [
        // Recorded late: only the dates count.
        put(5000, april(8)),
        ...first,
        take(10000, april(6)),
      ]);
      expect(dayOf(again, CalendarMark.milestoneReached), april(8));
    });

    test('une suspension repousse le palier prévu et l\'arrivée', () {
      final stop = Suspension(testDay, Day(2027, 5, 10));
      final v = view(
        p(stops: [stop], milestones: [Milestone('Casque', 30000)]),
        [put(20000, april(1))],
      );
      expect(dayOf(v, CalendarMark.milestoneExpected), stop.until.addDays(10));
      expect(dayOf(v, CalendarMark.arrival), stop.until.addDays(80));
      expect(dayOf(v, CalendarMark.suspended), testDay);
      expect(dayOf(v, CalendarMark.suspensionEnd), stop.until);
      expect(v.suspensions, [stop]);
    });

    test('sans rythme, rien n\'est prévu', () {
      final v = view(
        p(planned: 0, milestones: [Milestone('Casque', 30000)]),
        [],
      );
      expect(dayOf(v, CalendarMark.arrival), isNull);
      expect(dayOf(v, CalendarMark.milestoneExpected), isNull);
      expect(v.lastMonth, april(1));
    });

    test('un objectif réuni garde sa vraie date', () {
      final v = view(p(target: 20000), [put(20000, april(3))]);
      expect(dayOf(v, CalendarMark.arrival), april(3));
      expect(v.events[april(3)]!.last.text, 'Objectif atteint');
    });

    test('du premier événement au dernier, même dans 30 ans', () {
      final v = view(p(target: 100000000, planned: 270000), [
        put(1000, Day(2027, 2, 3)),
      ]);
      expect(v.firstMonth, Day(2027, 2, 1));
      expect(v.lastMonth.year, greaterThan(2050));
      expect(v.lastMonth.day, 1);
      expect(v.events, hasLength(3));
    });
  });

  group('à l\'écran', () {
    Future<TestApp> open(
      WidgetTester tester,
      Project project,
      List<Movement> moves, {
      double textScale = 1,
      Size size = const Size(360, 1900),
    }) async {
      final app = await pumpApp(
        tester,
        snapshot: budget(project, moves),
        textScale: textScale,
        size: size,
      );
      await app.tap(find.byIcon(MilegoIcons.flag));
      return app;
    }

    testWidgets('le mois d\'aujourd\'hui, et le détail d\'un jour', (
      tester,
    ) async {
      final app = await open(tester, p(), [put(5000, april(5))]);
      expect(find.text('Avril 2027'), findsOneWidget);
      // The 1st of April 2027 is a Thursday.
      expect(
        tester.getCenter(find.text('1')).dx,
        moreOrLessEquals(tester.getCenter(find.text('J')).dx, epsilon: 1),
      );
      expect(find.text('Versement'), findsOneWidget);
      await app.tapText('5');
      expect(find.text('5 avril'), findsWidgets);
      expect(find.text('Versement'), findsNWidgets(2));
      expect(find.text('+5${nb}000${nb}F'), findsWidgets);
    });

    testWidgets('d\'un mois à l\'autre, sans sortir du projet', (tester) async {
      final app = await open(tester, p(planned: 0), [put(5000, april(5))]);
      IconButton button(String tooltip) => tester.widget(
        find.ancestor(
          of: find.byTooltip(tooltip),
          matching: find.byType(IconButton),
        ),
      );
      expect(button('Mois suivant').onPressed, isNull);
      expect(find.text("Aujourd'hui"), findsNothing);
      await app.tap(find.byTooltip('Mois précédent'));
      expect(find.text('Mars 2027'), findsOneWidget);
      expect(button('Mois précédent').onPressed, isNull);
      await app.tapText("Aujourd'hui");
      expect(find.text('Avril 2027'), findsOneWidget);
    });

    testWidgets('un jour se lit en entier', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, p(milestones: [Milestone('Casque', 5000)]), [
        put(5000, april(5)),
      ]);
      expect(
        find.bySemanticsLabel('5 avril, versement, palier Casque atteint'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    for (final (scale, size) in const [
      (1.0, Size(320, 1900)),
      (2.0, Size(320, 2600)),
    ]) {
      testWidgets('une case montre tous ses symboles, $scale', (tester) async {
        await open(
          tester,
          p(
            target: 5000,
            milestones: [Milestone('Casque', 3000)],
            stops: [Suspension(april(5), april(8))],
          ),
          [put(6000, april(5)), take(500, april(5))],
          textScale: scale,
          size: size,
        );
        final cell = find.ancestor(
          of: find.text('5'),
          matching: find.byType(GestureDetector),
        );
        final box = tester.getRect(cell.first);
        for (final icon in [
          MilegoIcons.plus,
          MilegoIcons.minus,
          MilegoIcons.check,
          MilegoIcons.pause,
          MilegoIcons.trophy,
        ]) {
          final mark = find.descendant(
            of: cell.first,
            matching: find.byIcon(icon),
          );
          expect(mark, findsOneWidget);
          final rect = tester.getRect(mark);
          expect(box.expandToInclude(rect), box);
          expect(rect.width, greaterThanOrEqualTo(10));
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('mis en pause, un projet suspendu ne reprend pas', (
      tester,
    ) async {
      final stopped = p(stops: [Suspension(april(5), april(20))]);
      final app = await open(tester, stopped.pause(testDay), []);
      await app.tapText('10');
      expect(find.text('Fin de la suspension'), findsOneWidget);
      expect(find.text('Reprise'), findsNothing);
    });

    testWidgets('un jour suspendu se lit aussi', (tester) async {
      final semantics = tester.ensureSemantics();
      final stop = Suspension(testDay, april(20));
      final app = await open(tester, p(stops: [stop]), []);
      expect(find.bySemanticsLabel('12 avril, suspendu'), findsOneWidget);
      await app.tapText('12');
      expect(find.text('Projet suspendu'), findsOneWidget);
      semantics.dispose();
    });

    for (final size in const [Size(320, 640), Size(360, 640)]) {
      testWidgets('tout tient à 200 %, $size', (tester) async {
        final app = await open(
          tester,
          p(
            stops: [Suspension(april(12), april(20))],
            milestones: [
              Milestone('Casque intégral de la grande marque', 5000),
            ],
          ),
          [put(5000, april(5))],
          textScale: 2,
          size: size,
        );
        await app.tapText('5');
        await app.tap(find.byTooltip('Mois suivant'));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
