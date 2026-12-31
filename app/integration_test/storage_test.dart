import 'dart:convert';
import 'dart:io';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:milego/data/key_store.dart';
import 'package:milego/data/media_files.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('la base chiffrée fonctionne sur le téléphone', (tester) async {
    // Its own namespace: running this test never touches a real budget.
    final keys = SecureKeyStore(namespace: 'milego_test');
    final key = generateDatabaseKey();
    await keys.write(key);
    expect(await SecureKeyStore(namespace: 'milego_test').read(), key);

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/storage_test.db');
    if (file.existsSync()) await deleteBudgetFiles(file);
    var db = await openBudgetDatabase(file, key: key);
    await BudgetRepository(db).record([
      for (var i = 0; i < 5000; i++)
        Movement(
          id: 'm$i',
          kind: MovementKind.income,
          date: Day(2027, 1 + i % 12, 1 + i % 28),
          amount: 1000 + i,
          to: Pocket.unallocated,
          note: 'mouvement $i',
        ),
    ]);
    await db.close();

    final watch = Stopwatch()..start();
    db = await openBudgetDatabase(file, key: key);
    final repo = BudgetRepository(db);
    final snapshot = await repo.load();
    final opening = watch.elapsedMilliseconds;
    expect(snapshot.journal.total, 5000 * 1000 + 4999 * 5000 ~/ 2);

    final header = file.readAsBytesSync().sublist(0, 16);
    expect(latin1.decode(header), isNot(contains('SQLite format')));

    watch.reset();
    final backup = await encodeBackup(BackupContent(snapshot), 'mot de passe');
    final export = watch.elapsedMilliseconds;
    watch.reset();
    final restored = await decodeBackup(backup, 'mot de passe');
    final import = watch.elapsedMilliseconds;
    expect(restored.budget.journal.total, snapshot.journal.total);

    await db.close();
    await deleteBudgetFiles(file);
    // ignore: avoid_print
    print('TIMINGS open+load=$opening export=$export import=$import ms');
  });

  testWidgets('une base du schéma 4 s\'ouvre, puis garde une photo', (
    tester,
  ) async {
    final key = generateDatabaseKey();
    final dir = Directory('${(await getTemporaryDirectory()).path}/schema4');
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync();
    final file = File('${dir.path}/budget.db');
    final moto = Project(
      id: 'moto',
      name: 'Moto',
      target: 100000,
      plannedMonthly: 10000,
      createdOn: Day(2027, 4, 1),
    );

    // Back to what the previous version of the app wrote.
    var db = await openBudgetDatabase(file, key: key);
    await BudgetRepository(db).saveProject(moto);
    for (final sql in [
      'DROP TABLE suspensions',
      'DROP TABLE project_media_items',
      'ALTER TABLE projects DROP COLUMN description',
      'ALTER TABLE projects DROP COLUMN deadline',
      'PRAGMA user_version = 4',
    ]) {
      await db.customStatement(sql);
    }
    await db.close();

    db = await openBudgetDatabase(file, key: key);
    final repository = BudgetRepository(db);
    final project = (await repository.load()).projects.single;
    expect(project.name, 'Moto');
    expect(project.description, isEmpty);
    expect(project.deadline, isNull);

    final files = FileMediaFiles.nextTo(file);
    final picked = File('${dir.path}/picked')..writeAsBytesSync([1, 2, 3]);
    await files.keep('photo', picked);
    expect(picked.existsSync(), isFalse);
    await repository.addMedia('moto', [('photo', MediaKind.photo)]);
    await sweepMedia(file, await repository.load());
    expect(await files.read('photo'), [1, 2, 3]);

    await db.close();
    dir.deleteSync(recursive: true);
  });
}
