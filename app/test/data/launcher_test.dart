import 'dart:io';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/app.dart';
import 'package:milego/core/today.dart';
import 'package:milego/data/backup_files.dart';
import 'package:milego/data/key_store.dart';
import 'package:milego/data/launcher.dart';
import 'package:milego/data/providers.dart';
import 'package:milego/reminders/reminder_scheduler.dart';

import '../support.dart';

void main() {
  late Directory dir;
  late File file;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('milego');
    file = File('${dir.path}/budget.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<String?> createBudget() async {
    final keys = MemoryKeyStore();
    final ready = await launch(file: file, keys: keys) as LaunchReady;
    await ready.repository.saveEnvelope(envelope('taxi'));
    await ready.close();
    return keys.key;
  }

  test('le premier lancement range une clé, le second la réutilise', () async {
    final key = await createBudget();
    final keys = MemoryKeyStore(key);
    final ready = await launch(file: file, keys: keys) as LaunchReady;
    expect((await ready.repository.load()).envelopes.single.name, 'taxi');
    expect(keys.key, key);
    await ready.close();
  });

  test('une photo que plus rien ne montre disparaît au lancement', () async {
    final keys = MemoryKeyStore(await createBudget());
    final orphan = File('${dir.path}/media/orphan')
      ..createSync(recursive: true);
    final ready = await launch(file: file, keys: keys) as LaunchReady;
    expect(orphan.existsSync(), isFalse);
    await ready.close();
  });

  test('sans coffre utilisable, aucun fichier n\'est créé', () async {
    final keys = MemoryKeyStore()..failsToWrite = true;
    await expectLater(launch(file: file, keys: keys), throwsStateError);
    expect(dir.listSync(), isEmpty);
  });

  test('clé perdue ou erronée, base abîmée : rien n\'est modifié', () async {
    final key = await createBudget();
    final before = file.readAsBytesSync();
    final lost = MemoryKeyStore();
    expect(await launch(file: file, keys: lost), isA<LaunchUnreadable>());
    expect(lost.key, isNull);
    final other = MemoryKeyStore(generateDatabaseKey());
    expect(await launch(file: file, keys: other), isA<LaunchUnreadable>());
    expect(file.readAsBytesSync(), before);

    final cut = before.sublist(0, before.length ~/ 2);
    file.writeAsBytesSync(cut);
    final result = await launch(file: file, keys: MemoryKeyStore(key));
    expect(result, isA<LaunchUnreadable>());
    expect(file.readAsBytesSync(), cut);
  });

  test('mettre de côté ne remplace jamais un ancien fichier', () async {
    for (final content in ['un', 'deux']) {
      file.writeAsStringSync(content);
      await setAsideDatabase(file, Day(2027, 4, 10));
    }
    expect(file.existsSync(), isFalse);
    expect(
      {for (final f in dir.listSync()) (f as File).readAsStringSync()},
      {'un', 'deux'},
    );
    expect(
      File('${dir.path}/budget-2027-04-10.unreadable.db').existsSync(),
      isTrue,
    );
  });

  test('saut de date', () {
    final closed = Day(2027, 1, 1);
    expect(isSuspiciousJump(null, closed), isFalse);
    expect(isSuspiciousJump(closed, closed.addDays(62)), isFalse);
    expect(isSuspiciousJump(closed, closed.addDays(63)), isTrue);
  });

  /// The database works in its own isolate, in real time: two seconds of it,
  /// however fast the images between are.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 80; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  testWidgets('repartir de zéro garde l\'ancien fichier', (tester) async {
    await tester.runAsync(createBudget);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          clockProvider.overrideWithValue(() => DateTime(2027, 4, 10, 12)),
          databaseFileProvider.overrideWith((_) => file),
          keyStoreProvider.overrideWithValue(MemoryKeyStore()),
        ],
        child: const MilegoApp(),
      ),
    );
    await settle(tester);
    expect(find.text('Réessayer'), findsOneWidget);
    await tester.tap(find.text('Repartir de zéro'));
    await settle(tester);
    expect(file.existsSync(), isTrue);
    await tester.tap(find.text('Mettre de côté et repartir'));
    await settle(tester);
    expect(find.text('Créer mon budget'), findsOneWidget);
    expect(
      File('${dir.path}/budget-2027-04-10.unreadable.db').existsSync(),
      isTrue,
    );
    await tester.pumpWidget(const Placeholder());
    await settle(tester);
  });

  group('importer quand le budget ne s\'ouvre pas', () {
    late MemoryBackupFiles files;
    late MemoryScheduler reminders;
    String? budgetKey;

    Future<void> open(WidgetTester tester, MemoryKeyStore keys) async {
      await tester.runAsync(() async => budgetKey = await createBudget());
      files = MemoryBackupFiles();
      reminders = MemoryScheduler();
      final codec = PlainBackupCodec();
      files.picked = await codec.encode(
        BackupContent(
          BudgetSnapshot(
            envelopes: [envelope('food', name: 'Alimentation')],
            reserves: [
              Reserve(
                id: 'r',
                name: 'Rentrée',
                target: 10,
                due: Day(2027, 9, 15),
              ),
            ],
            journal: journalWith(unallocated: 700),
          ),
        ),
        'sept chèvres',
      );
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            clockProvider.overrideWithValue(() => DateTime(2027, 4, 10, 12)),
            databaseFileProvider.overrideWith((_) => file),
            keyStoreProvider.overrideWithValue(keys),
            backupFilesProvider.overrideWithValue(files),
            backupCodecProvider.overrideWithValue(codec),
            reminderSchedulerProvider.overrideWithValue(reminders),
          ],
          child: const MilegoApp(),
        ),
      );
      await settle(tester);
      await tester.tap(find.text('Importer une sauvegarde'));
      await settle(tester);
      await tester.tap(find.text('Choisir le fichier'));
      await settle(tester);
    }

    Future<void> read(WidgetTester tester, String password) async {
      await tester.enterText(find.byType(TextField), password);
      await tester.pump();
      await tester.tap(find.text('Ouvrir la sauvegarde'));
      await settle(tester);
    }

    Iterable<String> names() =>
        dir.listSync().map((f) => f.uri.pathSegments.last);

    for (final (name, keys) in [
      ('clé perdue', MemoryKeyStore.new),
      ('coffre en panne', () => MemoryKeyStore()..failsToRead = true),
    ]) {
      testWidgets(name, (tester) async {
        await open(tester, keys());
        await read(tester, 'sept chèvres');
        await tester.tap(find.text('Retrouver ce budget'));
        for (var i = 0; i < 10; i++) {
          await settle(tester);
          if (find.text('Retrouver ce budget').evaluate().isEmpty) break;
        }
        await settle(tester);
        expect(find.text('Alimentation'), findsOneWidget);
        expect(names(), contains('budget-2027-04-10.unreadable.db'));
        expect(reminders.asked, 1);
        await tester.pumpWidget(const Placeholder());
        await settle(tester);
      });
    }

    testWidgets('coffre de nouveau lisible : l\'ancien budget revient', (
      tester,
    ) async {
      final keys = MemoryKeyStore()..failsToRead = true;
      await open(tester, keys);
      await read(tester, 'sept chèvres');
      keys
        ..slots[defaultKeySlot] = budgetKey!
        ..failsToRead = false;
      await tester.tap(find.text('Retrouver ce budget'));
      await settle(tester);
      await settle(tester);
      expect(names().where((n) => n.contains('unreadable')), isEmpty);
      await tester.tap(find.text('Annuler'));
      await settle(tester);
      expect(find.text('taxi'), findsWidgets);
      await tester.pumpWidget(const Placeholder());
      await settle(tester);
    });

    testWidgets('mauvais mot de passe : fichier à sa place', (tester) async {
      await open(tester, MemoryKeyStore());
      final before = file.readAsBytesSync();
      await read(tester, 'autre');
      expect(find.textContaining('Mot de passe incorrect'), findsOneWidget);
      expect(file.readAsBytesSync(), before);
      expect(names().where((n) => n.contains('unreadable')), isEmpty);
    });

    testWidgets('base neuve impossible : fichier remis à sa place', (
      tester,
    ) async {
      await open(
        tester,
        MemoryKeyStore()
          ..failsToRead = true
          ..failsToWrite = true,
      );
      final before = file.readAsBytesSync();
      await read(tester, 'sept chèvres');
      await tester.tap(find.text('Retrouver ce budget'));
      await settle(tester);
      expect(file.readAsBytesSync(), before);
      expect(names().where((n) => n.contains('unreadable')), isEmpty);
      expect(find.textContaining("Ce n'est pas enregistré"), findsOneWidget);
    });
  });

  group('fin de période', () {
    final fun = envelope('fun', leftover: Leftover.toProject);
    BudgetSnapshot budget() => BudgetSnapshot(
      envelopes: [fun],
      projects: [project()],
      journal: journalWith(held: {fun.pocket: 4000}),
      settings: BudgetSettings(closedThrough: Day(2027, 4, 29)),
    );

    testWidgets('le mois se clôture, appli ouverte', (tester) async {
      final app = await pumpApp(
        tester,
        snapshot: budget(),
        today: Day(2027, 4, 30),
      );
      await app.goTo(Day(2027, 5, 1));
      final s = await app.load();
      expect(s.journal.balance(s.mainProject!.pocket), 4000);
    });

    testWidgets('une date improbable demande confirmation', (tester) async {
      final app = await pumpApp(
        tester,
        snapshot: budget(),
        today: Day(2027, 4, 30),
      );
      await app.goTo(Day(2030, 1, 3));
      expect(find.text('Nous sommes bien le 3 janvier 2030 ?'), findsOneWidget);
      await app.tapText('Non');
      var s = await app.load();
      expect(s.journal.balance(fun.pocket), 4000);
      expect(s.settings.closedThrough, Day(2027, 4, 29));
      await app.goTo(Day(2030, 1, 4));
      await app.tapText('Oui');
      s = await app.load();
      expect(s.journal.balance(fun.pocket), 0);
    });

    testWidgets('minuit passe pendant la question', (tester) async {
      final app = await pumpApp(
        tester,
        snapshot: budget(),
        today: Day(2027, 4, 30),
      );
      await app.goTo(Day(2030, 1, 3));
      await app.goTo(Day(2030, 1, 4));
      await app.tapText('Oui');
      expect((await app.load()).settings.closedThrough, Day(2030, 1, 3));
    });
  });

  test('un coffre en panne ne perd jamais l\'ancienne clé', () async {
    final old = await createBudget();
    final keys = MemoryKeyStore(old)..failsToRead = true;
    expect(await launch(file: file, keys: keys), isA<LaunchVaultFailure>());
    final aside = await setAsideDatabase(file, testDay);
    var ready = await launch(file: file, keys: keys) as LaunchReady;
    await ready.repository.saveEnvelope(envelope('new'));
    await ready.close();
    keys.failsToRead = false;
    expect(keys.key, old);

    // Both budgets open again, each with its own key.
    ready = await launch(file: file, keys: keys) as LaunchReady;
    expect((await ready.repository.load()).envelopes.single.name, 'new');
    await ready.close();
    ready = await launch(file: aside, keys: keys) as LaunchReady;
    expect((await ready.repository.load()).envelopes.single.name, 'taxi');
    await ready.close();
  });

  test('remettre l\'ancien fichier remplace une base neuve ratée', () async {
    final old = await createBudget();
    final aside = await setAsideDatabase(file, testDay);
    // A full phone creates the file, then fails to write in it.
    file.createSync();
    await putBackDatabase(file, aside);
    final ready = await launch(file: file, keys: MemoryKeyStore(old));
    expect(
      (await (ready as LaunchReady).repository.load()).envelopes.single.name,
      'taxi',
    );
    await ready.close();
    expect(aside.existsSync(), isFalse);
  });

  test('un coffre en panne laisse une issue sans rien effacer', () async {
    await createBudget();
    final before = file.readAsBytesSync();
    final broken = MemoryKeyStore()..failsToRead = true;
    expect(await launch(file: file, keys: broken), isA<LaunchVaultFailure>());
    expect(file.readAsBytesSync(), before);
    await setAsideDatabase(file, Day(2027, 4, 10));
    final ready = await launch(file: file, keys: broken) as LaunchReady;
    await ready.close();
    deleteSetAsideDatabases(file);
    expect(dir.listSync().map((f) => f.path), contains(file.path));
    expect(dir.listSync().where((f) => f.path.contains('unreadable')), isEmpty);
  });
}
