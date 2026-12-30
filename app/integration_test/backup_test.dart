import 'dart:io';
import 'dart:typed_data';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/app.dart';
import 'package:milego/core/today.dart';
import 'package:milego/data/backup_files.dart';
import 'package:milego/data/key_store.dart';
import 'package:milego/data/launcher.dart';
import 'package:milego/data/providers.dart';
import 'package:milego/reminders/reminder_plan.dart';
import 'package:milego/reminders/reminder_scheduler.dart';
import 'package:path_provider/path_provider.dart';

/// The file picker belongs to Android: a test cannot tap in it.
final class _KeptFile implements BackupFiles {
  Uint8List? kept;

  @override
  Future<bool> save(String name, Uint8List bytes) async {
    kept = bytes;
    return true;
  }

  @override
  Future<Uint8List?> pick() async => kept;
}

final class _NoReminders implements ReminderScheduler {
  @override
  Future<void> askPermission() async {}

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {}
}

BudgetSnapshot _budget() {
  final today = Day(2027, 4, 7);
  final food = Envelope(
    id: 'food',
    name: 'Alimentation',
    position: 0,
    createdOn: Day(2027, 4, 1),
  );
  return BudgetSnapshot(
    envelopes: [food],
    projects: [
      Project(
        id: 'moto',
        name: 'Moto',
        target: 100000,
        plannedMonthly: 10000,
        createdOn: Day(2027, 4, 1),
      ),
    ],
    reserves: [
      Reserve(id: 'party', name: 'Fête', target: 6000, due: Day(2027, 9, 15)),
    ],
    settings: BudgetSettings(closedThrough: Day(2027, 3, 31)),
    journal: Journal([
      Movement(
        id: 'a',
        kind: MovementKind.opening,
        date: Day(2027, 4, 1),
        amount: 90000,
        to: Pocket.unallocated,
      ),
      Movement(
        id: 'b',
        kind: MovementKind.allocation,
        date: Day(2027, 4, 1),
        amount: 40000,
        from: Pocket.unallocated,
        to: food.pocket,
      ),
      Movement(
        id: 'c',
        kind: MovementKind.expense,
        date: today,
        amount: 2500,
        from: food.pocket,
        note: 'Marché',
      ),
    ]),
  );
}

/// Everything but the settings, which remember the backup itself.
Map<String, Object?> _content(BudgetSnapshot s) =>
    snapshotToJson(s)..remove('settings');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sauvegarder, tout supprimer, retrouver', (tester) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/backup_test.db');
    await deleteBudgetFiles(file);
    final keys = SecureKeyStore(namespace: 'milego_backup_test');
    final seeded = await launch(file: file, keys: keys) as LaunchReady;
    await seeded.repository.replaceAll(_budget());
    final before = _content(await seeded.repository.load());
    await seeded.close();

    Future<void> until(Finder finder) async {
      for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expect(finder, findsWidgets);
    }

    Future<void> tap(Finder finder) async {
      await until(finder);
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
      await tester.tap(finder.first);
      await tester.pumpAndSettle();
    }

    Future<void> fill(String label, String text) async {
      final field = find.widgetWithText(TextField, label);
      await until(field);
      await tester.ensureVisible(field);
      await tester.enterText(field, text);
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          clockProvider.overrideWithValue(() => DateTime(2027, 4, 7, 12)),
          databaseFileProvider.overrideWith((_) => file),
          keyStoreProvider.overrideWithValue(keys),
          reminderSchedulerProvider.overrideWithValue(_NoReminders()),
          backupFilesProvider.overrideWithValue(_KeptFile()),
        ],
        child: const MilegoApp(),
      ),
    );
    await tap(find.byTooltip('Réglages'));
    await tap(find.text('Sauvegarder mon budget'));
    await fill('Mot de passe', 'motdepasse');
    await fill('Le même, encore une fois', 'motdepasse');
    await tap(find.byType(Checkbox));
    await tap(find.text('Créer la sauvegarde'));
    await until(find.textContaining("Dernière sauvegarde : aujourd'hui"));

    await tap(find.text('Tout supprimer'));
    await fill('Écris SUPPRIMER', 'SUPPRIMER');
    await tap(find.text('Supprimer mes données'));

    await tap(find.text("J'ai déjà une sauvegarde"));
    await tap(find.text('Choisir le fichier'));
    await fill('Mot de passe', 'motdepasse');
    await tap(find.text('Ouvrir la sauvegarde'));
    await tap(find.text('Retrouver ce budget'));
    await until(find.text('Argent reçu'));

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    final ready = await launch(file: file, keys: keys) as LaunchReady;
    expect(_content(await ready.repository.load()), before);
    await ready.close();
    await deleteBudgetFiles(file);
  });
}
