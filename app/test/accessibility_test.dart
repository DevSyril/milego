import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
    'enveloppes': icon(Icons.mail_outline),
    'enveloppe': icon(Icons.mail_outline, ['Loisirs']),
    'réserve': icon(Icons.mail_outline, ['Rentrée']),
    'projet': icon(Icons.savings_outlined),
    'fin du projet': icon(Icons.savings_outlined, ['Terminer le projet']),
    'modifier le projet': icon(Icons.savings_outlined, ['Ajuster le projet']),
    'historique': icon(Icons.receipt_long_outlined),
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
    'réglages': icon(Icons.settings_outlined),
    'sauvegarde': icon(Icons.settings_outlined, ['Sauvegarder mon budget']),
    'import': (app) async {
      app.files.picked = await app.codec.encode(budget(), 'motdepasse');
      await icon(Icons.settings_outlined, [
        'Importer une sauvegarde',
        'Choisir le fichier',
      ])(app);
      await app.fill('Mot de passe', 'autre');
      await app.tapText('Ouvrir la sauvegarde');
    },
    'statistiques': icon(Icons.settings_outlined, ['Mes statistiques']),
    'suppression': icon(Icons.settings_outlined, ['Tout supprimer']),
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
        for (var step = 0; step < 2; step++) {
          await app.tapText('Continuer');
          await check(tester);
        }
        semantics.dispose();
      });
    });
  }
}
