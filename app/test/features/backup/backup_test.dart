import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/data/backup_files.dart';

import '../../support.dart';

const nb = '\u202F';
const password = 'sept chèvres';

void main() {
  final food = envelope('food', name: 'Alimentation');
  final swept = envelope(
    'food',
    name: 'Alimentation',
    leftover: Leftover.toUnallocated,
  );

  BudgetSnapshot budget({
    int held = 15000,
    Envelope? e,
    BudgetSettings settings = const BudgetSettings(),
    List<Reserve> reserves = const [],
  }) => BudgetSnapshot(
    envelopes: [e ?? food],
    reserves: reserves,
    journal: journalWith(held: {food.pocket: held}),
    settings: settings,
  );

  Future<TestApp> openExport(WidgetTester tester, {double scale = 1}) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(),
      textScale: scale,
      size: scale > 1 ? const Size(360, 640) : const Size(360, 1000),
    );
    await app.tap(find.byTooltip('Réglages'));
    await app.tapText('Sauvegarder mon budget');
    return app;
  }

  Future<void> fillExport(TestApp app) async {
    await app.fill('Mot de passe', password);
    await app.fill('Le même, encore une fois', password);
    await app.tap(find.byType(CheckboxListTile));
  }

  Uint8List file(BudgetSnapshot s) => utf8.encode(
    jsonEncode({'password': password, 'budget': snapshotToJson(s)}),
  );

  Future<TestApp> openImport(
    WidgetTester tester,
    Uint8List? picked, {
    BudgetSnapshot? current,
    Day? today,
  }) async {
    final app = await pumpApp(
      tester,
      snapshot: current ?? budget(),
      today: today,
      size: const Size(360, 1000),
    );
    app.files.picked = picked;
    await app.tap(find.byTooltip('Réglages'));
    await app.tapText('Importer une sauvegarde');
    await app.tapText('Choisir le fichier');
    return app;
  }

  Future<void> read(TestApp app, {String typed = password}) async {
    await app.fill('Mot de passe', typed);
    await app.tapText('Ouvrir la sauvegarde');
  }

  group('exporter', () {
    testWidgets('puis tout supprimer et importer', (tester) async {
      final app = await openExport(tester);
      await fillExport(app);
      await app.tapText('Créer la sauvegarde');
      expect(app.files.saved.keys, ['milego-2027-04-10.milego']);
      expect((await app.load()).settings.exportedOn, testDay);
      expect(find.text("Dernière sauvegarde : aujourd'hui."), findsOneWidget);

      final before = await app.load();
      await app.repository.deleteEverything();
      await tester.pumpAndSettle();
      app.files.picked = app.files.saved.values.single;
      await app.tapText('Importer une sauvegarde');
      await app.tapText('Choisir le fichier');
      await read(app);
      await app.tapText('Retrouver ce budget');
      expect(snapshotToJson(await app.load()), snapshotToJson(before));
      expect(find.text('Alimentation'), findsOneWidget);
    });

    testWidgets('le mot de passe est demandé deux fois, et compris', (
      tester,
    ) async {
      final app = await openExport(tester);
      bool ready() => isEnabled(tester, 'Créer la sauvegarde');
      await fillExport(app);
      expect(ready(), isTrue);
      await app.tap(find.byType(CheckboxListTile));
      expect(ready(), isFalse);
      await app.tap(find.byType(CheckboxListTile));
      await app.fill('Le même, encore une fois', 'sept chevres');
      expect(ready(), isFalse);
      expect(find.text('Les deux sont différents'), findsOneWidget);
      await app.fill('Mot de passe', '1234567');
      await app.fill('Le même, encore une fois', '1234567');
      expect(ready(), isFalse);
      expect(find.text('Encore 1 caractère'), findsOneWidget);
    });

    testWidgets('renoncer ou échouer ne compte pas', (tester) async {
      final app = await openExport(tester);
      await fillExport(app);
      app.files.saves = false;
      await app.tapText('Créer la sauvegarde');
      expect((await app.load()).settings.exportedOn, isNull);
      expect(isEnabled(tester, 'Créer la sauvegarde'), isTrue);
      app.files.error = PlatformException(code: 'x');
      await app.tapText('Créer la sauvegarde');
      expect(
        find.text("La sauvegarde n'est pas enregistrée. Réessaie."),
        findsOneWidget,
      );
      expect((await app.load()).settings.exportedOn, isNull);
    });

    ProjectMedia media(String id, MediaKind kind) => ProjectMedia(
      id: id,
      projectId: 'moto',
      kind: kind,
      position: id.length,
    );
    BudgetSnapshot withMedia(List<ProjectMedia> media) => BudgetSnapshot(
      envelopes: [food],
      journal: journalWith(held: {food.pocket: 1000}),
      projects: [project()],
      media: media,
    );
    const videosStay =
        'Les photos de tes projets sont dans la sauvegarde, pas les vidéos.';

    testWidgets('les photos reviennent avec le budget, pas les vidéos', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        snapshot: withMedia([
          media('a', MediaKind.photo),
          media('film', MediaKind.video),
          media('absent', MediaKind.photo),
        ]),
        size: const Size(360, 1000),
      );
      app.media.files.addAll({'a': testPhoto, 'film': testPhoto});
      await app.tap(find.byTooltip('Réglages'));
      await app.tapText('Sauvegarder mon budget');
      expect(find.text(videosStay), findsOneWidget);
      await fillExport(app);
      await app.tapText('Créer la sauvegarde');

      await app.tapText('Tout supprimer');
      await app.fill('Écris SUPPRIMER', 'SUPPRIMER');
      await app.tapText('Supprimer mes données');
      expect(app.media.files, isEmpty);
      final read = await app.codec.decode(
        app.files.saved.values.single,
        password,
      );
      expect(read.photos.keys, ['a']);
    });

    testWidgets('sans vidéo, rien de plus à lire', (tester) async {
      await openExport(tester);
      expect(find.text(videosStay), findsNothing);
    });

    testWidgets('annuler un import retrouve aussi les photos', (tester) async {
      final backup = BackupContent(withMedia([media('b', MediaKind.photo)]), {
        'b': testPhoto,
      });
      final app = await openImport(
        tester,
        await PlainBackupCodec().encode(backup, password),
        current: withMedia([media('a', MediaKind.photo)]),
      );
      app.media.files['a'] = testPhoto;
      await read(app);
      await app.tapText('Remplacer mon budget');
      expect([for (final m in (await app.load()).media) m.id], ['b']);
      expect(app.media.files.keys, containsAll(['a', 'b']));
      await app.tapText('Annuler');
      expect([for (final m in (await app.load()).media) m.id], ['a']);
      expect(app.media.files.keys, contains('a'));
    });

    testWidgets('plus de place pour les photos : rien n\'est remplacé', (
      tester,
    ) async {
      final backup = BackupContent(withMedia([media('b', MediaKind.photo)]), {
        'b': testPhoto,
      });
      final app = await openImport(
        tester,
        await PlainBackupCodec().encode(backup, password),
      );
      app.media.error = const FileSystemException('full');
      await read(app);
      await app.tapText('Remplacer mon budget');
      expect(find.textContaining("Ce n'est pas enregistré."), findsOneWidget);
      expect((await app.load()).projects, isEmpty);
    });

    testWidgets('des photos trop lourdes sont signalées avant d\'écrire', (
      tester,
    ) async {
      final app = await openExport(tester);
      await fillExport(app);
      app.codec.result = Uint8List(maxBackupBytes + 1);
      await app.tapText('Créer la sauvegarde');
      expect(
        find.text(
          'Tes photos sont trop lourdes pour une sauvegarde. Retires-en '
          'quelques-unes.',
        ),
        findsOneWidget,
      );
      expect(app.files.saved, isEmpty);
      expect((await app.load()).settings.exportedOn, isNull);
    });

    testWidgets('pendant le chiffrement', (tester) async {
      final app = await openExport(tester);
      await fillExport(app);
      final delay = Completer<void>();
      app.codec.delay = delay.future;
      await tester.tap(find.text('Créer la sauvegarde'));
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Créer la sauvegarde'));
      await tester.pump();
      delay.complete();
      await tester.pumpAndSettle();
      expect(app.codec.encoded, 1);
    });

    testWidgets('tout tient à 200 %', (tester) async {
      final app = await openExport(tester, scale: 2);
      await fillExport(app);
      await app.tapText('Créer la sauvegarde');
      expect(app.files.saved, hasLength(1));
    });
  });

  group('importer', () {
    testWidgets('aperçu, remplacement, annulation', (tester) async {
      final app = await openImport(
        tester,
        file(
          budget(
            held: 85000,
            settings: BudgetSettings(
              exportedOn: Day(2027, 4, 2),
              hidesAmounts: true,
            ),
          ),
        ),
      );
      await read(app);
      expect(find.text('Sauvegarde du 2 avril'), findsOneWidget);
      expect(find.text('2 mouvements, 85${nb}000${nb}F'), findsOneWidget);
      expect((await app.load()).journal.total, 15000);
      await app.tapText('Remplacer mon budget');
      var s = await app.load();
      expect((s.journal.total, s.settings.hidesAmounts), (85000, false));
      await app.tapText('Annuler');
      s = await app.load();
      expect((s.journal.total, s.settings.exportedOn), (15000, null));
    });

    for (final (name, bytes, typed, message) in [
      ('mauvais mot de passe', file(budget()), 'autre', 'Mot de passe incorr'),
      ('fichier étranger', utf8.encode('x'), 'x', "n'est pas une sauvegarde"),
      (
        'version future',
        utf8.encode('{"version": 2}'),
        'x',
        "vient d'une version plus récente",
      ),
    ]) {
      testWidgets(name, (tester) async {
        final app = await openImport(tester, bytes);
        await read(app, typed: typed);
        expect(find.textContaining(message), findsOneWidget);
        expect(find.text('Remplacer mon budget'), findsNothing);
        expect((await app.load()).journal.total, 15000);
      });
    }

    testWidgets('fichier trop gros, ou renoncement', (tester) async {
      final app = await openImport(tester, null);
      expect(find.text('Ouvrir la sauvegarde'), findsNothing);
      app.files.error = const BackupTooLarge();
      await app.tapText('Choisir le fichier');
      expect(
        find.text("Ce fichier n'est pas une sauvegarde Milego."),
        findsOneWidget,
      );
    });

    testWidgets('panne : budget intact, fichier gardé', (tester) async {
      final app = await openImport(tester, file(budget(held: 85000)));
      await read(app);
      await app.failWrites();
      await app.tapText('Remplacer mon budget');
      expect(find.textContaining("Ce n'est pas enregistré"), findsOneWidget);
      expect((await app.load()).journal.total, 15000);
      expect(isEnabled(tester, 'Remplacer mon budget'), isTrue);
    });

    testWidgets('une vieille sauvegarde clôture ses périodes', (tester) async {
      final app = await openImport(
        tester,
        file(
          budget(
            e: swept,
            settings: BudgetSettings(closedThrough: Day(2027, 4, 12)),
          ),
        ),
        today: Day(2027, 5, 20),
      );
      await read(app);
      await app.tapText('Remplacer mon budget');
      final s = await app.load();
      expect(s.settings.closedThrough, Day(2027, 5, 19));
      expect(s.journal.balance(Pocket.unallocated), 15000);
    });

    testWidgets('trop vieille : la date est demandée avant', (tester) async {
      final app = await openImport(
        tester,
        file(
          budget(
            held: 700,
            e: swept,
            settings: BudgetSettings(closedThrough: Day(2027, 2, 1)),
          ),
        ),
      );
      final before = snapshotToJson(await app.load());
      await read(app);
      await app.tapText('Remplacer mon budget');
      expect(find.textContaining('Nous sommes bien le 10 avril'), findsOne);
      expect(find.textContaining('Ta sauvegarde est ancienne'), findsOne);
      await app.tapText('Non');
      expect(snapshotToJson(await app.load()), before);

      await app.tapText('Remplacer mon budget');
      app.pass(const Duration(seconds: 30));
      await tester.pump(const Duration(seconds: 30));
      await app.tapText('Oui');
      final s = await app.load();
      expect(s.settings.closedThrough, Day(2027, 4, 9));
      expect(s.journal.balance(food.pocket), 700);
      expect(find.textContaining('Nous sommes bien'), findsNothing);
      await app.tapText('Annuler');
      expect(snapshotToJson(await app.load()), before);
    });

    testWidgets('des rappels demandent la permission', (tester) async {
      final app = await openImport(
        tester,
        file(
          budget(
            reserves: [
              Reserve(
                id: 'r',
                name: 'Rentrée',
                target: 10,
                due: Day(2027, 9, 15),
              ),
            ],
          ),
        ),
      );
      app.reminders.asked = 0;
      await read(app);
      await app.tapText('Remplacer mon budget');
      expect(app.reminders.asked, 1);
      expect(app.reminders.calls.last, isNotEmpty);
    });
  });

  testWidgets('la carte : 30 jours, plus tard, puis sauvegarde', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      snapshot: budget(),
      today: Day(2027, 4, 30),
      size: const Size(360, 1200),
    );
    final card = find.text('Sauvegarder ton budget');
    expect(card, findsNothing);
    await app.goTo(Day(2027, 5, 1));
    expect(card, findsOneWidget);
    await app.tapText('Plus tard');
    expect(card, findsNothing);
    await app.goTo(Day(2027, 5, 7));
    expect(card, findsNothing);
    await app.goTo(Day(2027, 5, 8));
    expect(card, findsOneWidget);
    await app.tapText('Sauvegarder');
    await fillExport(app);
    await app.tapText('Créer la sauvegarde');
    expect(card, findsNothing);
    expect(app.reminders.calls.last.single.at, DateTime(2027, 6, 7, 18));
  });

  testWidgets('au démarrage', (tester) async {
    final app = await pumpApp(tester, size: const Size(360, 1000));
    app.files.picked = file(budget());
    await app.tapText("J'ai déjà une sauvegarde");
    await app.tapText('Choisir le fichier');
    await read(app);
    await app.tapText('Retrouver ce budget');
    expect(find.text('Alimentation'), findsOneWidget);
    expect(find.text('Annuler'), findsNothing);
    expect((await app.load()).journal.total, 15000);
  });
}
