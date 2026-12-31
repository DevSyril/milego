import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/lock/authenticator.dart';

import 'support.dart';

/// Every screen: readable contrast, large enough targets, all of them named.
void main() {
  final food = envelope('food', name: 'Alimentation', essential: true);
  final fun = envelope('fun', name: 'Loisirs', position: 1);
  final moto = project();
  final school = Reserve(
    id: 'school',
    name: 'Rentrée',
    target: 9000,
    due: Day(2027, 4, 30),
  );

  BudgetSnapshot budget({BudgetSettings settings = const BudgetSettings()}) =>
      BudgetSnapshot(
        envelopes: [food, fun],
        projects: [moto],
        reserves: [school],
        settings: settings,
        postponed: [
          PostponedPurchase(
            id: 'p',
            name: 'Casque',
            price: 12000,
            envelopeId: 'fun',
            remindOn: Day(2027, 4, 9),
          ),
        ],
        journal: journalWith(
          unallocated: 8000,
          held: {food.pocket: 1000, fun.pocket: 42000, moto.pocket: 60000},
          then: [
            movement(
              MovementKind.expense,
              3000,
              from: food.pocket,
              on: Day(2027, 4, 2),
            ),
          ],
        ),
      );

  Future<void> Function(TestApp) texts(List<String> labels) => (app) async {
    for (final label in labels) {
      await app.tapText(label);
    }
  };
  Future<void> Function(TestApp) icon(
    IconData icon, [
    List<String> then = const [],
  ]) => (app) async {
    await app.tap(find.byIcon(icon));
    await texts(then)(app);
  };

  final screens = <String, Future<void> Function(TestApp)>{
    'accueil': (_) async {},
    'accueil masqué': (app) => app.tap(find.byTooltip('Masquer les montants')),
    'dépense': (app) async {
      await app.tap(find.byTooltip('Nouvelle dépense'));
      await app.type('500');
      await app.tapText('Détails');
    },
    'dépassement': texts(['Alimentation']),
    'enveloppes': icon(MilegoIcons.mail),
    'enveloppe': icon(MilegoIcons.mail, ['Loisirs']),
    'réserve': icon(MilegoIcons.mail, ['Rentrée']),
    'projet': icon(MilegoIcons.flag),
    'projets en carrousel, jour choisi': (app) async {
      await app.repository.saveProject(
        Project(
          id: 'land',
          name: 'Terrain',
          target: 900000,
          plannedMonthly: 20000,
          createdOn: Day(2027, 3, 1),
          description: 'Un terrain à Tsévié.',
          suspensions: [Suspension(testDay, Day(2027, 4, 20))],
        ),
      );
      await icon(MilegoIcons.flag, ['Terrain', '12'])(app);
    },
    'photos et vidéos': (app) async {
      final id = (await app.load()).projects.first.id;
      await app.repository.addMedia(id, [
        ('a', MediaKind.photo),
        ('b', MediaKind.video),
      ]);
      await icon(MilegoIcons.flag)(app);
      await app.tester.ensureVisible(find.text('Vidéo'));
      await app.tester.pumpAndSettle();
    },
    'vidéo en grand': (app) async {
      final id = (await app.load()).projects.first.id;
      await app.repository.addMedia(id, [('b', MediaKind.video)]);
      await icon(MilegoIcons.flag, ['Vidéo'])(app);
    },
    'suspendre': icon(MilegoIcons.flag, ['Suspendre pour une période']),
    'fin du projet': icon(MilegoIcons.flag, ['Terminer le projet']),
    'modifier le projet': icon(MilegoIcons.flag, ['Ajuster le projet']),
    'bilan': icon(MilegoIcons.chartNoAxesColumn),
    'bilan de la semaine': icon(MilegoIcons.chartNoAxesColumn, ['Semaine']),
    "bilan de l'année": icon(MilegoIcons.chartNoAxesColumn, ['Année']),
    'historique': (app) => app.openHistory(),
    'revenu': texts(['Argent reçu']),
    'déplacer': texts(['À répartir']),
    'achat': (app) async {
      await app.tapText("Je peux me l'offrir ?");
      await app.fill('Prix', '900000');
      await app.tap(find.widgetWithText(ChoiceChip, 'Loisirs'));
    },
    'faire le point': (app) async {
      await app.tapText('Compter');
      await app.fill('Argent que tu as vraiment', '90000');
      await app.tapText('Continuer');
    },
    'réglages': icon(MilegoIcons.settings),
    'sauvegarde': icon(MilegoIcons.settings, ['Sauvegarder mon budget']),
    'import': (app) async {
      app.files.picked = await app.codec.encode(
        BackupContent(budget()),
        'motdepasse',
      );
      await icon(MilegoIcons.settings, [
        'Importer une sauvegarde',
        'Choisir le fichier',
      ])(app);
      await app.fill('Mot de passe', 'autre');
      await app.tapText('Ouvrir la sauvegarde');
    },
    'statistiques': icon(MilegoIcons.settings, ['Mes statistiques']),
    'suppression': icon(MilegoIcons.settings, ['Tout supprimer']),
  };

  Future<void> check(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  }

  for (final brightness in Brightness.values) {
    group(brightness.name, () {
      for (final MapEntry(key: name, value: open) in screens.entries) {
        testWidgets(name, (tester) async {
          final semantics = tester.ensureSemantics();
          final app = await pumpApp(
            tester,
            snapshot: budget(),
            brightness: brightness,
            size: const Size(360, 1400),
          );
          await open(app);
          await check(tester);
          semantics.dispose();
        });
      }

      testWidgets('verrou', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpApp(
          tester,
          snapshot: budget(settings: const BudgetSettings(isLocked: true)),
          brightness: brightness,
          phone: (p) => p.answer = AuthResult.unavailable,
        );
        await check(tester);
        semantics.dispose();
      });

      testWidgets('démarrage', (tester) async {
        final semantics = tester.ensureSemantics();
        final app = await pumpApp(
          tester,
          brightness: brightness,
          size: const Size(360, 1400),
        );
        await check(tester);
        await app.begin();
        await check(tester);
        for (var step = 0; step < 2; step++) {
          await app.tapText('Continuer');
          await check(tester);
        }
        semantics.dispose();
      });
    });
  }
}
