import 'dart:io';

import 'package:budget_storage/budget_storage.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'drift/budget/generated/schema.dart';
import 'fixtures.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late File file;
  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('migration');
    addTearDown(() => dir.deleteSync(recursive: true));
  });

  /// Written by the version of the app that only knew [schema].
  void useFile(int schema) =>
      file = File('test/v$schema.db').copySync('${dir.path}/b.db');

  Database raw() => sqlite3.open(file.path)
    ..execute("PRAGMA cipher = 'chacha20'")
    ..execute("PRAGMA key = 'raw:$testKey'");

  for (final schema in [1, 2, 3]) {
    test('un budget au schéma $schema est retrouvé à l\'identique', () async {
      useFile(schema);
      for (var opening = 0; opening < 2; opening++) {
        final db = await openBudgetDatabase(file, key: testKey);
        final s = await BudgetRepository(db).load();
        expect(describe(s), describe(fullSnapshot(schema: schema)));
        expect(s.reserves.first.dueDay, 15);
        await db.close();
      }
    });

    test('la structure migrée depuis $schema est celle du schéma 4', () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final db = BudgetDatabase(await verifier.startAt(schema));
      await verifier.migrateAndValidate(db, 4);
      await db.close();
    });

    test('une migration interrompue depuis $schema ne change rien', () async {
      useFile(schema);
      // The last step will fail: this column is already there.
      raw()
        ..execute('ALTER TABLE settings ADD COLUMN main_project_id TEXT')
        ..close();
      await expectLater(
        openBudgetDatabase(file, key: testKey),
        throwsA(anything),
      );
      final db = raw();
      expect(db.userVersion, schema);
      expect(
        db.select('SELECT * FROM settings').columnNames,
        schema < 3 ? isNot(contains('is_locked')) : contains('is_locked'),
      );
      expect(db.select('SELECT * FROM movements'), hasLength(9));
      db.close();
    });
  }

  test('en mémoire, une base neuve a le schéma 4', () async {
    final db = BudgetDatabase(NativeDatabase.memory());
    expect(
      describe(await BudgetRepository(db).load()),
      describe(BudgetSnapshot.empty),
    );
    await db.close();
  });
}
