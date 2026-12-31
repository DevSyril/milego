import 'dart:io';
import 'dart:typed_data';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milego/data/media_files.dart';

import '../support.dart';

void main() {
  late Directory dir;
  late File database;
  late FileMediaFiles files;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('media');
    database = File('${dir.path}/budget.db')..writeAsStringSync('db');
    files = FileMediaFiles.nextTo(database);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Set<String> kept() => {
    for (final f in Directory('${dir.path}/media').listSync())
      f.uri.pathSegments.last,
  };

  test('garder un fichier efface la copie du sélecteur', () async {
    final picked = File('${dir.path}/picked.jpg')..writeAsBytesSync([1, 2]);
    await files.keep('a', picked);
    expect(await files.read('a'), [1, 2]);
    expect(picked.existsSync(), isFalse);
    expect(await files.read('absent'), isNull);
  });

  test('une écriture qui échoue laisse l\'ancien fichier entier', () async {
    await files.write('a', testPhoto);
    // The new content cannot be written.
    Directory('${dir.path}/media/a.part').createSync();
    await expectLater(
      files.write('a', Uint8List(1)),
      throwsA(isA<FileSystemException>()),
    );
    expect(await files.read('a'), testPhoto);
  });

  test('photo ou vidéo, selon le nom du fichier', () {
    expect(mediaKindOf('/x/IMG_1.JPG'), MediaKind.photo);
    expect(mediaKindOf('/x/a.heic'), MediaKind.photo);
    // The names older phones give to their videos.
    for (final name in ['a.3gpp', 'a.mpeg', 'a.mp4', 'a.MOV', 'a.ts']) {
      expect(mediaKindOf('/x/$name'), MediaKind.video);
    }
    expect(mediaKindOf('/x/a', 'image/jpeg'), MediaKind.photo);
  });

  test('les copies du sélecteur s\'effacent, et rien d\'autre', () async {
    final copy = Directory('${dir.path}/0b7e2c5e-8b1a-4b55-9d0e-3c1f1d2a4b6c')
      ..createSync();
    File('${copy.path}/IMG_1.jpg').createSync();
    File('${dir.path}/scaled_IMG_1.jpg').createSync();
    Directory('${dir.path}/other').createSync();
    await deletePickedCopies(dir);
    expect(
      {for (final f in dir.listSync()) f.path.split('/').last},
      {'budget.db', 'other'},
    );
  });

  test('le nettoyage ne touche qu\'aux médias', () async {
    await files.sweep({});
    await files.write('a', testPhoto);
    await files.write('b', testPhoto);
    await files.sweep({'a'});
    expect(kept(), {'a'});
    expect(database.existsSync(), isTrue);
  });

  group('au lancement', () {
    final day = Day(2027, 1, 1);
    Project p(String id, ProjectStatus status) => Project(
      id: id,
      name: id,
      target: 10,
      plannedMonthly: 0,
      createdOn: day,
      status: status,
    );
    ProjectMedia photo(String id, String project) => ProjectMedia(
      id: id,
      projectId: project,
      kind: MediaKind.photo,
      position: 0,
    );
    final s = BudgetSnapshot(
      journal: Journal([]),
      projects: [
        p('active', ProjectStatus.active),
        p('paused', ProjectStatus.paused),
        p('done', ProjectStatus.completed),
      ],
      media: [photo('a', 'active'), photo('b', 'paused'), photo('c', 'done')],
    );
    setUp(() async {
      for (final id in ['a', 'b', 'c', 'lost']) {
        await files.write(id, testPhoto);
      }
    });

    test('restent ceux des projets en cours ou en pause', () async {
      await sweepMedia(database, s);
      expect(kept(), {'a', 'b'});
    });
    test('rien ne part tant qu\'un budget illisible est gardé', () async {
      File('${dir.path}/budget-2027-04-10.unreadable.db').createSync();
      await sweepMedia(database, s);
      expect(kept(), {'a', 'b', 'c', 'lost'});
    });
  });
}
