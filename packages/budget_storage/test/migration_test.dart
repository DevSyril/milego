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
  setUp(() {
    final dir = Directory.systemTemp.createTempSync('migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    // Written by the version of the app that only knew schema 1.
    file = File('test/v1.db').copySync('${dir.path}/b.db');
  });

  Database raw() => sqlite3.open(file.path)
    ..execute("PRAGMA cipher = 'chacha20'")
    ..execute("PRAGMA key = 'raw:$testKey'");

  test('un budget du lot 3 est retrouvé à l\'identique', () async {
    for (var opening = 0; opening < 2; opening++) {
      final db = await openBudgetDatabase(file, key: testKey);
      final s = await BudgetRepository(db).load();
      expect(describe(s), describe(fullSnapshot(v1: true)));
      expect(s.reserves.first.dueDay, 15);
      await db.close();
    }
  });

  test('la structure migrée est celle du schéma 2', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final db = BudgetDatabase(await verifier.startAt(1));
    await verifier.migrateAndValidate(db, 2);
    await db.close();
  });

  test('une migration interrompue ne change rien', () async {
    // The last step will fail: this column is already there.
    raw()
      ..execute('ALTER TABLE settings ADD COLUMN reconciled_on TEXT')
      ..close();
    await expectLater(
      openBudgetDatabase(file, key: testKey),
      throwsA(anything),
    );
    final db = raw();
    expect(db.userVersion, 1);
    expect(
      db.select('SELECT * FROM reserves').columnNames,
      isNot(contains('due_day')),
    );
    expect(db.select('SELECT * FROM movements'), hasLength(9));
    db.close();
  });

  test('en mémoire, une base neuve a le schéma 2', () async {
    final db = BudgetDatabase(NativeDatabase.memory());
    expect(
      describe(await BudgetRepository(db).load()),
      describe(BudgetSnapshot.empty),
    );
    await db.close();
  });
}
