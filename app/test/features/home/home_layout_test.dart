import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/art.dart';
import 'package:milego/core/envelope_paper.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/core/stitch_track.dart';

import '../../support.dart';

const nb = '\u202F';

final food = envelope('food', name: 'Alimentation');
final transport = envelope('transport', name: 'Transport', position: 1);
final health = envelope('health', name: 'Santé', position: 2);
final phone = envelope('phone', name: 'Communication', position: 3);

final _milestones = [Milestone('Caution', 60000), Milestone('Papiers', 300000)];

/// Everything the home screen can hold, with one envelope in each state.
BudgetSnapshot full({Project? following}) {
  final p = following ?? project().copyWith(milestones: _milestones);
  return BudgetSnapshot(
    envelopes: [food, transport, health, phone],
    projects: [p],
    postponed: [
      PostponedPurchase(
        id: 'p',
        name: 'Casque',
        price: 12000,
        envelopeId: 'transport',
        remindOn: Day(2027, 4, 9),
      ),
    ],
    journal: journalWith(
      unallocated: 1234000,
      held: {
        food.pocket: 42000,
        transport.pocket: 22000,
        phone.pocket: 6000,
        p.pocket: 90000,
      },
      then: [
        for (final (e, amount) in [(transport, 14000), (phone, 8000)])
          movement(
            MovementKind.expense,
            amount,
            from: e.pocket,
            on: Day(2027, 4, 9),
          ),
      ],
    ),
  );
}

void main() {
  testWidgets("les quatre états d'une enveloppe", (tester) async {
    await pumpApp(tester, snapshot: full(), size: const Size(390, 1800));
    EnvelopePaper paperOf(String name) => tester.widget(
      find.ancestor(of: find.text(name), matching: find.byType(EnvelopePaper)),
    );
    Finder inside(String name, Finder finder) => find.descendant(
      of: find.ancestor(
        of: find.text(name),
        matching: find.byType(EnvelopePaper),
      ),
      matching: finder,
    );

    expect(paperOf('Alimentation').art, Art.food);
    expect(paperOf('Alimentation').isEmpty, isFalse);
    expect(inside('Alimentation', find.byType(Icon)), findsNothing);

    expect(paperOf('Transport').art, Art.transport);
    expect(
      inside('Transport', find.byIcon(MilegoIcons.trendingUp)),
      findsOneWidget,
    );
    expect(inside('Transport', find.text('part vite')), findsOneWidget);

    expect(paperOf('Santé').art, Art.health);
    expect(paperOf('Santé').isEmpty, isTrue);
    expect(inside('Santé', find.text('0${nb}F')), findsOneWidget);

    expect(paperOf('Communication').art, isNull);
    expect(
      inside('Communication', find.byIcon(MilegoIcons.circleAlert)),
      findsOneWidget,
    );
    expect(
      inside('Communication', find.text('il manque 2${nb}000${nb}F')),
      findsOneWidget,
    );
  });

  final old = project(createdOn: Day(2026, 6, 1));
  for (final (name, p, saved, text) in [
    ('en route', project(), 60000, 'Arrivée estimée'),
    ('atteint', project(target: 60000), 60000, 'Objectif atteint'),
    (
      'en pause',
      project().copyWith(status: ProjectStatus.paused),
      60000,
      'En pause',
    ),
    ("à l'arrêt", old, 0, "Projet à l'arrêt"),
    (
      'sans cotisation',
      project(monthly: 0),
      0,
      "Indique une cotisation pour voir ta date d'arrivée",
    ),
  ]) {
    testWidgets('projet $name', (tester) async {
      final app = await pumpApp(
        tester,
        snapshot: BudgetSnapshot(
          envelopes: [food],
          projects: [p],
          journal: journalWith(held: {p.pocket: saved}),
        ),
      );
      StitchTrack track() => tester.widget(find.byType(StitchTrack));
      expect(find.text(text), findsOneWidget);
      expect(track().progress, saved / p.target);
      expect(track().isPaused, p.status == ProjectStatus.paused);
      await app.tap(find.byIcon(MilegoIcons.flag));
      expect(find.text(text), findsOneWidget);
      expect(track().progress, saved / p.target);
    });
  }

  for (final size in const [Size(320, 640), Size(360, 640), Size(390, 844)]) {
    for (final scale in [1.0, 2.0]) {
      for (final brightness in Brightness.values) {
        testWidgets('rien ne déborde ni ne reste caché : '
            '${size.width.toInt()} × ${size.height.toInt()}, '
            '${(scale * 100).toInt()} %, ${brightness.name}', (tester) async {
          final app = await pumpApp(
            tester,
            snapshot: full(),
            size: size,
            textScale: scale,
            brightness: brightness,
          );

          /// The last words of a tab end above the floating button.
          Future<void> clearsDock(Finder scroll, Finder last) async {
            await tester.drag(scroll, const Offset(0, -9000));
            await tester.pumpAndSettle();
            expect(
              tester.getBottomLeft(last).dy,
              lessThan(
                tester.getTopLeft(find.byTooltip('Nouvelle dépense')).dy,
              ),
            );
            final ask = find.text("Je peux me l'offrir ?");
            if (ask.evaluate().isNotEmpty) {
              expect(
                tester.getBottomLeft(last).dy,
                lessThan(tester.getTopLeft(ask).dy),
              );
            }
          }

          final scroll = find.byType(SingleChildScrollView).first;
          await clearsDock(scroll, find.text('Compter'));
          await app.tap(find.byIcon(MilegoIcons.flag));
          await clearsDock(scroll, find.text('Archiver'));
          await app.tap(find.byIcon(MilegoIcons.mail));
          await clearsDock(
            find.byType(CustomScrollView),
            find.text('Nouvelle réserve'),
          );
          await app.tap(find.byIcon(MilegoIcons.receiptText));
          await clearsDock(
            find.byType(CustomScrollView).evaluate().isEmpty
                ? find.byType(ListView)
                : find.byType(CustomScrollView),
            find.text('Argent de départ'),
          );
        });
      }
    }
  }

  group('le fermoir est à sa place', () {
    const width = 324.0;
    const height = 34.0;
    for (final stops in [
      const <double>[],
      const [.5],
      const [.1, .3, .5, .7, .9],
    ]) {
      test('${stops.length} paliers', () {
        final path = StitchPath(width: width, height: height, stops: stops);
        expect(path.pointAt(0), const Offset(12, height + 14));
        for (final stop in [...stops, 1.0]) {
          final at = path.pointAt(stop);
          expect(at.dx, closeTo(12 + stop * 300, .01));
          // Every milestone stands on the ground.
          expect(at.dy, closeTo(height + 14, .01));
        }
        for (var p = .05; p < 1; p += .1) {
          final at = path.pointAt(p);
          expect(at.dx, closeTo(12 + p * 300, .01));
          expect(at.dy, inInclusiveRange(14, height + 14));
        }
      });
    }

    test('au sommet de la seule arche, à mi-chemin', () {
      final path = StitchPath(width: width, height: height);
      expect(path.pointAt(.5).dy, closeTo(14, .01));
    });
  });
}
