import 'dart:io';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

final today = Day(2027, 4, 1);

void main() {
  test('une erreur d\'écriture ne révèle ni montant ni note', () async {
    final repo = await newRepository();
    final secret = Movement(
      id: 'dup',
      kind: MovementKind.income,
      date: today,
      amount: 123456,
      to: Pocket.unallocated,
      note: 'salaire-secret',
    );
    await repo.record([secret]);
    final challenge = fullSnapshot().challenges.first;
    for (final write in [
      () => repo.record([secret]),
      () => repo.replaceAll(
        BudgetSnapshot(
          journal: Journal([secret]),
          challenges: [challenge, challenge],
        ),
      ),
    ]) {
      await expectLater(
        write(),
        throwsA(
          isA<DatabaseException>()
              .having((e) => e.resultCode, 'code', 19)
              .having(
                (e) => '$e',
                'text',
                allOf(
                  isNot(contains('123456')),
                  isNot(contains('secret')),
                  isNot(contains('9000')),
                ),
              ),
        ),
      );
    }
  });
  test('base tronquée : erreur précise', () async {
    final dir = Directory.systemTemp.createTempSync('budget_storage');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/b.db');
    final db = await openBudgetDatabase(file, key: testKey);
    await BudgetRepository(db).replaceAll(fullSnapshot());
    await db.close();
    final bytes = file.readAsBytesSync();
    file.writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2));
    Future<void> openAndLoad() async {
      final damaged = await openBudgetDatabase(file, key: testKey);
      try {
        await BudgetRepository(damaged).load();
      } finally {
        await damaged.close();
      }
    }

    await expectLater(openAndLoad(), throwsA(isA<StorageException>()));
  });
}
