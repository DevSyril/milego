import 'dart:io';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/app.dart';
import 'package:milego/data/key_store.dart';
import 'package:milego/data/launcher.dart';
import 'package:milego/data/providers.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('une journée complète, puis la réouverture', (tester) async {
    // Its own file and vault entry: never a real budget.
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/daily_test.db');
    await deleteBudgetFiles(file);
    final keys = SecureKeyStore(namespace: 'milego_daily_test');

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> until(Finder finder) async {
      for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expect(finder, findsWidgets);
    }

    Future<void> fill(String label, String text) async {
      final field = find.widgetWithText(TextField, label);
      await tester.ensureVisible(field);
      await tester.enterText(field, text);
      // The real keyboard slides in without the test being told.
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
    }

    Future<void> openApp() => tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        retry: (_, _) => null,
        overrides: [
          databaseFileProvider.overrideWith((_) => file),
          keyStoreProvider.overrideWithValue(keys),
        ],
        child: const MilegoApp(),
      ),
    );

    Future<void> close() async {
      // Periods are closed behind the screen: let that end first.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }

    await openApp();
    await until(find.text('Créer mon budget'));
    await tap(find.text('Créer mon budget'));
    await until(find.textContaining("Combien d'argent as-"));
    await fill('Argent disponible', '60000');
    await tap(find.text('Continuer'));
    await tap(find.text('Loyer'));
    await fill('Loyer, par mois (facultatif)', '40000');
    await tap(find.text('Loisirs'));
    await fill('Loisirs, par mois (facultatif)', '3000');
    await tap(find.text('Continuer'));
    await fill('Ton projet', 'Moto');
    await fill('Montant à réunir', '500000');
    await tap(find.text('Choisir une échéance'));
    await tap(find.text('OK'));
    await fill('Cotisation par mois', '10000');
    await tap(find.text('Continuer'));
    await tap(find.text('Commencer'));
    await until(find.textContaining('Arrivée estimée'));

    await tap(find.byTooltip('Nouvelle dépense'));
    await tap(find.widgetWithText(InkWell, '5').last);
    await tap(find.widgetWithText(InkWell, '000').last);
    await tap(find.widgetWithText(FilledButton, 'Loisirs'));
    await until(find.text("D'où vient cet argent ?"));
    await tap(find.textContaining('Prendre').first);
    await until(find.text('Argent reçu'));

    await tap(find.text('Argent reçu'));
    await fill('Montant reçu', '20000');
    await tap(find.text('Continuer'));
    await tap(find.text('Confirmer'));
    await until(find.textContaining('Arrivée estimée'));

    await close();
    await openApp();
    await until(find.textContaining('Arrivée estimée'));

    await close();
    final ready = await launch(file: file, keys: keys) as LaunchReady;
    final s = await ready.repository.load();
    expect(s.journal.total, 60000 - 5000 + 20000);
    final fun = s.envelopes.singleWhere((e) => e.name == 'Loisirs');
    final rent = s.envelopes.singleWhere((e) => e.name == 'Loyer');
    // 3 000 F were funded, then 2 000 F covered the overspending.
    expect(s.journal.balance(fun.pocket), 0);
    expect(s.journal.balance(rent.pocket), 40000);
    expect(s.journal.balance(s.mainProject!.pocket), 10000);
    expect(s.journal.balance(Pocket.unallocated), 25000);
    await ready.close();
    await deleteBudgetFiles(file);
  });
}
