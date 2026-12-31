import 'dart:convert';
import 'dart:typed_data';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

const password = 'Édith & 7 chèvres';

Matcher failsWith(BackupError error) =>
    throwsA(isA<BackupException>().having((e) => e.error, 'error', error));

void main() {
  final photos = {
    'z-photo': Uint8List.fromList([for (var i = 0; i < 5000; i++) i % 251]),
    'a-photo': Uint8List.fromList([0xff, 0xd8, 0]),
  };
  final content = BackupContent(fullSnapshot(), photos);
  final onlyPhotos = fullSnapshot().withMedia([
    for (final m in fullSnapshot().media)
      if (photos.containsKey(m.id)) m,
  ]);
  late Uint8List backup;
  setUpAll(() async => backup = await encodeBackup(content, password));

  /// The backup with one part of its JSON changed.
  Uint8List altered(void Function(Map<String, dynamic> json) change) {
    final json = jsonDecode(utf8.decode(backup)) as Map<String, dynamic>;
    change(json);
    return utf8.encode(jsonEncode(json));
  }

  test('export puis import dans une autre base : mêmes données', () async {
    final full = fullSnapshot();
    final first = await newRepository();
    await first.replaceAll(full);
    final exported = await first.load();
    expect(describe(exported), describe(full));

    final second = await newRepository();
    final read = await decodeBackup(
      await encodeBackup(BackupContent(exported, photos), password),
      password,
    );
    expect(read.photos, photos);
    await second.replaceAll(read.budget);
    final imported = await second.load();
    // The videos and the photos of an ended project stay behind.
    expect(describe(imported), describe(onlyPhotos));
    expect(imported.journal.total, full.journal.total);
    expect(snapshotToJson(imported), snapshotToJson(onlyPhotos));
  });
  test('instantané vide', () async {
    final bytes = await encodeBackup(
      BackupContent(BudgetSnapshot.empty),
      password,
    );
    final read = await decodeBackup(bytes, password);
    expect(describe(read.budget), describe(BudgetSnapshot.empty));
    expect(read.photos, isEmpty);
  });
  group('photos', () {
    Map<String, dynamic> json(BackupContent c) =>
        jsonDecode(jsonEncode(contentToJson(c))) as Map<String, dynamic>;

    test('seules celles des projets en cours, avec leur fichier', () {
      final read = contentFromJson(
        json(
          BackupContent(fullSnapshot(), {
            'z-photo': photos['z-photo']!,
            'film': Uint8List(3),
            'beach': Uint8List(3),
          }),
        ),
      );
      expect(read.photos.keys, ['z-photo']);
      expect([for (final m in read.budget.media) m.id], ['z-photo']);
    });
    test('une sauvegarde sans photos se lit', () {
      final old = json(content)..remove('photos');
      final read = contentFromJson(old);
      expect(read.photos, isEmpty);
      expect(read.budget.media, isEmpty);
    });
    test('une photo sans fiche est ignorée', () {
      final odd = json(content);
      (odd['photos'] as Map)['../budget.db'] = base64Encode([1]);
      expect(contentFromJson(odd).photos.keys, unorderedEquals(photos.keys));
    });
    test('un nom de fichier piégé ou une photo illisible est refusé', () {
      final path = json(content);
      (path['media'] as List).first['id'] = '../budget.db';
      (path['photos'] as Map)['../budget.db'] = base64Encode([1]);
      expect(() => contentFromJson(path), throwsFormatException);
      final broken = json(content);
      (broken['photos'] as Map)['z-photo'] = 3;
      expect(() => contentFromJson(broken), throwsFormatException);
    });
  });
  test('deux exports sont différents', () async {
    expect(await encodeBackup(content, password), isNot(backup));
  });
  test('contenu illisible', () {
    final text = utf8.decode(backup);
    expect(text, contains('budget-backup'));
    for (final secret in ['Loisirs', 'Moto', 'envelopes', password]) {
      expect(text, isNot(contains(secret)));
    }
  });
  test('mot de passe vide refusé à l\'export', () async {
    await expectLater(encodeBackup(content, ''), throwsArgumentError);
  });
  test('mauvais mot de passe ou fichier modifié', () async {
    final wrong = failsWith(BackupError.wrongPasswordOrDamaged);
    await expectLater(decodeBackup(backup, 'autre'), wrong);
    final flipped = altered((json) {
      final data = base64Decode(json['data'] as String);
      data[data.length ~/ 2] ^= 1;
      json['data'] = base64Encode(data);
    });
    await expectLater(decodeBackup(flipped, password), wrong);
    final weaker = altered((json) => (json['kdf'] as Map)['iterations'] = 3);
    await expectLater(decodeBackup(weaker, password), wrong);
  });
  test('fichier qui n\'est pas une sauvegarde', () async {
    final files = {
      'vide': Uint8List(0),
      'tronqué': backup.sublist(0, backup.length ~/ 2),
      'PNG': Uint8List.fromList([0x89, 0x50, 0x4e, 0x47, 13, 10, 26, 10, 0]),
      'liste JSON': utf8.encode('[1, 2]'),
      'mémoire': altered((j) => (j['kdf'] as Map)['memory'] = 10000000),
      'passes': altered((j) => (j['kdf'] as Map)['iterations'] = 1000000),
      'parallélisme': altered((j) => (j['kdf'] as Map)['parallelism'] = 500),
      'sel': altered((j) => (j['kdf'] as Map)['salt'] = '???'),
      'nonce court': altered((j) => j['nonce'] = 'AAAA'),
      'sans données': altered((j) => j.remove('data')),
    };
    for (final MapEntry(key: name, value: bytes) in files.entries) {
      await expectLater(
        decodeBackup(bytes, password),
        failsWith(BackupError.notABackup),
        reason: name,
      );
    }
  });
  test('version future', () async {
    await expectLater(
      decodeBackup(altered((json) => json['version'] = 2), password),
      failsWith(BackupError.unsupportedVersion),
    );
  });
  test('sauvegarde d\'avant le schéma 2', () {
    final json =
        jsonDecode(jsonEncode(snapshotToJson(fullSnapshot(schema: 1))))
            as Map<String, dynamic>;
    json.remove('postponed');
    json.remove('usage');
    for (final key in [
      'reconciledOn',
      'exportedOn',
      'backupLaterOn',
      'isLocked',
      'hidesAmounts',
      'mainProjectId',
    ]) {
      (json['settings'] as Map).remove(key);
    }
    for (final r in json['reserves'] as List) {
      (r as Map).remove('dueDay');
    }
    for (final p in json['projects'] as List) {
      (p as Map)
        ..remove('resumedOn')
        ..remove('description')
        ..remove('deadline')
        ..remove('suspensions');
    }
    json.remove('media');
    expect(describe(snapshotFromJson(json)), describe(fullSnapshot(schema: 1)));
  });
  test('JSON incohérent refusé', () {
    Map<String, Object?> json() =>
        jsonDecode(jsonEncode(snapshotToJson(fullSnapshot())))
            as Map<String, Object?>;
    expect(describe(snapshotFromJson(json())), describe(fullSnapshot()));
    void rejects(void Function(Map<String, dynamic> json) change) {
      final changed = json();
      change(changed);
      expect(() => snapshotFromJson(changed), throwsFormatException);
    }

    rejects((j) => j.remove('envelopes'));
    rejects((j) => (j['movements'] as List).first['amount'] = -5);
    rejects((j) => (j['movements'] as List).first['amount'] = 1.5);
    rejects((j) => (j['movements'] as List).first['kind'] = 'gift');
    rejects((j) => (j['movements'] as List).first['date'] = '2027-02-30');
    rejects((j) {
      final movements = j['movements'] as List;
      movements.add(movements.first);
    });
    rejects((j) => (j['settings'] as Map)['startDay'] = 40);
    rejects((j) {
      for (final c in j['challenges'] as List) {
        c['state'] = 'active';
      }
    });
    for (final list in ['envelopes', 'reserves', 'projects', 'postponed']) {
      rejects((j) => (j[list] as List)[0]['id'] = (j[list] as List)[1]['id']);
    }
    rejects((j) => (j['challenges'] as List).add((j['challenges'] as List)[0]));
    for (final kind in ['envelope', 'reserve', 'project']) {
      rejects(
        (j) => (j['movements'] as List).first['to'] = {
          'kind': kind,
          'id': 'absent',
        },
      );
    }
    rejects((j) => (j['usage'] as List).first['millis'] = -1);
    rejects((j) => (j['media'] as List).first['projectId'] = 'absent');
    rejects((j) => (j['media'] as List).first['id'] = '../budget.db');
    rejects((j) => (j['media'] as List).first['kind'] = 'sound');
    rejects((j) => (j['media'] as List).add((j['media'] as List).first));
    rejects((j) {
      final media = j['media'] as List;
      for (var i = 0; i < 8; i++) {
        media.add({...media.first as Map<String, dynamic>, 'id': 'more$i'});
      }
    });
    rejects((j) {
      final suspensions = (j['projects'] as List).last['suspensions'] as List;
      suspensions.add(suspensions.first);
    });
    rejects((j) {
      final projects = j['projects'] as List;
      for (var i = 0; i < 3; i++) {
        projects.add({...projects.last as Map<String, dynamic>, 'id': 'p$i'});
      }
    });
  });

  group('import', () {
    test('garde le verrou et le masquage du téléphone', () async {
      final repo = await newRepository();
      await repo.setLocked(true);
      await repo.importBudget(fullSnapshot(schema: 2), today: Day(2027, 4, 10));
      var settings = (await repo.load()).settings;
      expect((settings.isLocked, settings.hidesAmounts), (true, false));
      expect(settings.startDay, 25);
      await repo.setLocked(false);
      await repo.importBudget(fullSnapshot(), today: Day(2027, 4, 10));
      settings = (await repo.load()).settings;
      expect((settings.isLocked, settings.hidesAmounts), (false, false));
      expect(settings.exportedOn, Day(2027, 4, 4));
    });
  });

  group('remplacement', () {
    test('écriture impossible : anciennes données intactes', () async {
      final repo = await newRepository();
      await repo.replaceAll(fullSnapshot());
      final before = describe(await repo.load());
      final twice = fullSnapshot().challenges.first;
      await expectLater(
        repo.replaceAll(
          BudgetSnapshot(journal: Journal([]), challenges: [twice, twice]),
        ),
        throwsA(anything),
      );
      expect(describe(await repo.load()), before);
    });
    test('remplace sans fusionner', () async {
      final repo = await newRepository();
      await repo.record([opening(777, Day(2027, 1, 1))]);
      await repo.replaceAll(fullSnapshot());
      expect(describe(await repo.load()), describe(fullSnapshot()));
    });
    test('tout supprimer', () async {
      final repo = await newRepository();
      await repo.replaceAll(fullSnapshot());
      await repo.deleteEverything();
      expect(describe(await repo.load()), describe(BudgetSnapshot.empty));
    });
  });
}
