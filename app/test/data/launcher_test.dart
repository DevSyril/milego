import 'dart:io';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/app.dart';
import 'package:milego/core/today.dart';
import 'package:milego/data/launcher.dart';
import 'package:milego/data/providers.dart';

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

  testWidgets('repartir de zéro garde l\'ancien fichier', (tester) async {
    await tester.runAsync(createBudget);
    Future<void> settle() async {
      for (var i = 0; i < 80; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 8)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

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
    await settle();
    expect(find.text('Réessayer'), findsOneWidget);
    await tester.tap(find.text('Repartir de zéro'));
    await settle();
    expect(file.existsSync(), isTrue);
    await tester.tap(find.text('Mettre de côté et repartir'));
    await settle();
    expect(find.text("Combien d'argent as-tu aujourd'hui ?"), findsOneWidget);
    expect(
      File('${dir.path}/budget-2027-04-10.unreadable.db').existsSync(),
      isTrue,
    );
    await tester.pumpWidget(const Placeholder());
    await settle();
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
      expect(s.journal.balance(s.activeProject!.pocket), 4000);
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
