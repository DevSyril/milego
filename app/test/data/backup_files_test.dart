import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:milego/data/backup_files.dart';

void main() {
  late Directory cache;
  setUp(() => cache = Directory.systemTemp.createTempSync('cache'));
  tearDown(() => cache.deleteSync(recursive: true));

  File copy() =>
      File('${cache.path}/file_dialog-1/budget.milego')
        ..createSync(recursive: true);

  test('la copie disparaît après lecture', () async {
    final bytes = await readPickedCopy(copy()..writeAsStringSync('ab'));
    expect(bytes, [97, 98]);
    expect(cache.listSync(), isEmpty);
  });

  test('un fichier de plus de 20 Mo est refusé, et sa copie effacée', () async {
    final big = copy();
    big.openSync(mode: FileMode.write)
      ..truncateSync(20 * 1024 * 1024 + 1)
      ..closeSync();
    await expectLater(readPickedCopy(big), throwsA(isA<BackupTooLarge>()));
    expect(cache.listSync(), isEmpty);
  });
}
