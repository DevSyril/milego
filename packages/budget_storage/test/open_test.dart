import 'dart:convert';
import 'dart:io';

import 'package:budget_storage/budget_storage.dart';
import 'package:test/test.dart';

void main() {
  late Directory dir;
  late File file;
  final key = 'ab' * 32;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('budget_storage');
    file = File('${dir.path}/budget.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> writeSecret() async {
    final db = await openBudgetDatabase(file, key: key);
    await db.customStatement(
      "INSERT INTO advice_refusals (\"key\", refused_on) "
      "VALUES ('secret-loyer', '2027-04-01')",
    );
    await db.close();
  }

  Future<List<String>> readKeys(BudgetDatabase db) async => [
    for (final row
        in await db.customSelect('SELECT "key" FROM advice_refusals').get())
      row.read<String>('key'),
  ];

  test('fichier illisible sans la clé', () async {
    await writeSecret();
    final content = latin1.decode(file.readAsBytesSync());
    expect(content, isNotEmpty);
    expect(content, isNot(contains('SQLite format')));
    expect(content, isNot(contains('secret-loyer')));
    expect(content, isNot(contains('advice_refusals')));
  });
  test('rouvrir avec la même clé', () async {
    await writeSecret();
    final db = await openBudgetDatabase(file, key: key);
    expect(await readKeys(db), ['secret-loyer']);
    await db.close();
  });
  test('mauvaise clé : erreur précise, fichier inchangé', () async {
    await writeSecret();
    final before = file.readAsBytesSync();
    await expectLater(
      openBudgetDatabase(file, key: 'cd' * 32),
      throwsA(isA<WrongKeyException>()),
    );
    expect(file.readAsBytesSync(), before);
    final db = await openBudgetDatabase(file, key: key);
    expect(await readKeys(db), ['secret-loyer']);
    await db.close();
  });
  test('clé mal formée refusée sans être révélée', () async {
    for (final bad in ['abc', "${'a' * 63}'"]) {
      await expectLater(
        openBudgetDatabase(file, key: bad),
        throwsA(
          isA<ArgumentError>().having(
            (e) => '$e',
            'message',
            isNot(contains(bad)),
          ),
        ),
      );
    }
    expect(file.existsSync(), isFalse);
  });
  test('clés aléatoires', () {
    final a = generateDatabaseKey();
    expect(a, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(generateDatabaseKey(), isNot(a));
  });
  test('suppression des fichiers', () async {
    await writeSecret();
    File('${file.path}-wal').writeAsStringSync('x');
    await deleteBudgetFiles(file);
    expect(dir.listSync(), isEmpty);
    await deleteBudgetFiles(file);
  });
}
