import 'dart:io';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/data/media_files.dart';
import 'package:milego/features/project/project_card_face.dart';
import 'package:milego/features/project/project_media.dart';

import '../../support.dart';

const add = 'Ajouter des photos ou des vidéos';
const erased =
    'Ses photos et vidéos seront effacées de Milego. Celles de ta galerie '
    'restent.';
const photo = MediaKind.photo;
const video = MediaKind.video;

void main() {
  final moto = Project(
    id: 'moto',
    name: 'Moto',
    target: 100000,
    plannedMonthly: 30000,
    createdOn: Day(2027, 3, 20),
  );

  Future<TestApp> open(
    WidgetTester tester, {
    List<MediaKind> media = const [],
    int saved = 0,
    double textScale = 1,
    Size size = const Size(360, 2600),
  }) async {
    final app = await pumpApp(
      tester,
      textScale: textScale,
      size: size,
      snapshot: BudgetSnapshot(
        envelopes: [envelope('fun', name: 'Loisirs')],
        projects: [moto],
        media: [
          for (final (i, kind) in media.indexed)
            ProjectMedia(id: 'm$i', projectId: 'moto', kind: kind, position: i),
        ],
        journal: journalWith(unallocated: 20000, held: {moto.pocket: saved}),
      ),
    );
    for (var i = 0; i < media.length; i++) {
      app.media.files['m$i'] = testPhoto;
    }
    await app.tap(find.byIcon(MilegoIcons.flag));
    return app;
  }

  void choose(TestApp app, List<MediaKind> kinds) => app.gallery.picked = [
    for (final (i, kind) in kinds.indexed)
      PickedMedia(File('/nonexistent/picked$i'), kind),
  ];
  Future<List<MediaKind>> kinds(TestApp app) async => [
    for (final m in (await app.load()).mediaOf('moto')) m.kind,
  ];
  final cover = find.descendant(
    of: find.byType(ProjectCardFace),
    matching: find.byType(Image),
  );
  final tiles = find.byType(MediaTile);

  testWidgets('deux photos et une vidéo', (tester) async {
    final app = await open(tester);
    expect(cover, findsNothing);
    choose(app, [photo, photo, video]);
    await app.tapText(add);
    expect(app.gallery.limits, [10]);
    expect(tiles, findsNWidgets(3));
    expect(cover, findsOneWidget);
    expect(find.text('Vidéo'), findsOneWidget);
    expect(find.text('3 sur 10'), findsOneWidget);
    expect(await kinds(app), [photo, photo, video]);
    expect(app.media.files, hasLength(3));
    expect(app.gallery.cleanings, 1);
  });

  testWidgets('la couverture est la première photo, pas une vidéo', (
    tester,
  ) async {
    final app = await open(tester);
    choose(app, [video]);
    await app.tapText(add);
    expect(cover, findsNothing);
    choose(app, [photo]);
    await app.tapText(add);
    expect(cover, findsOneWidget);
  });

  testWidgets('dix au plus', (tester) async {
    final app = await open(tester, media: List.filled(9, photo));
    choose(app, [photo]);
    await app.tapText(add);
    expect(app.gallery.limits, [1]);
    expect(find.text('10 sur 10'), findsOneWidget);
    expect(find.text(add), findsNothing);
  });

  testWidgets('une vidéo trop lourde ne retient pas les autres', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('milego');
    addTearDown(() => dir.deleteSync(recursive: true));
    final heavy = File('${dir.path}/heavy.mp4');
    // Takes no room: nothing is written in it.
    heavy.openSync(mode: FileMode.write)
      ..truncateSync(100 * 1024 * 1024 + 1)
      ..closeSync();
    final app = await open(tester);
    choose(app, [photo]);
    app.gallery.picked = [PickedMedia(heavy, video), ...app.gallery.picked];
    await app.tapText(add);
    expect(
      find.text('Cette vidéo est trop lourde : 100 Mo au plus.'),
      findsOneWidget,
    );
    expect(await kinds(app), [photo]);
  });

  testWidgets('téléphone plein : le dire, ne rien ajouter', (tester) async {
    final app = await open(tester);
    choose(app, [photo]);
    await app.failWrites();
    await app.tapText(add);
    expect(find.textContaining("Ce n'est pas enregistré."), findsOneWidget);
    expect(tiles, findsNothing);
    // It can be tried again.
    await app.tapText(add);
    expect(app.gallery.limits, hasLength(2));
  });

  testWidgets('la copie échoue : le dire, ne rien ajouter', (tester) async {
    final app = await open(tester);
    choose(app, [photo]);
    app.media.error = const FileSystemException('full');
    await app.tapText(add);
    expect(find.textContaining("Ce n'est pas enregistré."), findsOneWidget);
    expect(await kinds(app), isEmpty);
    expect(app.gallery.cleanings, 1);
  });

  testWidgets('renoncer ne change rien', (tester) async {
    final app = await open(tester);
    await app.tapText(add);
    expect(tiles, findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('une photo en grand, la retirer, la remettre', (tester) async {
    final app = await open(tester, media: [photo, video, photo]);
    await app.tap(tiles.first);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await app.tap(find.byTooltip('Retirer'));
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(await kinds(app), [video, photo]);
    await app.tapText('Annuler');
    expect((await app.load()).mediaOf('moto').first.id, 'm0');
    expect(app.media.files, contains('m0'));
  });

  testWidgets('en ajouter une ferme l\'annulation d\'un retrait', (
    tester,
  ) async {
    final app = await open(tester, media: List.filled(10, photo));
    await app.tap(tiles.first);
    await app.tap(find.byTooltip('Retirer'));
    expect(find.text('Annuler'), findsOneWidget);
    choose(app, [photo]);
    await app.tapText(add);
    expect(find.text('Annuler'), findsNothing);
    expect(find.text('10 sur 10'), findsOneWidget);
  });

  testWidgets('une photo illisible laisse une case neutre', (tester) async {
    final app = await open(tester, media: [photo, photo]);
    app.media.files.clear();
    await app.tap(find.byIcon(MilegoIcons.house));
    imageCache.clear();
    await app.tap(find.byIcon(MilegoIcons.flag));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Photo introuvable'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('une vidéo illisible le dit', (tester) async {
    final app = await open(tester, media: [video]);
    await app.tap(tiles);
    expect(find.text('Cette vidéo ne peut pas être lue.'), findsOneWidget);
    await app.tap(find.byTooltip('Retirer'));
    expect(await kinds(app), isEmpty);
  });

  testWidgets('archiver prévient, même s\'il reste de l\'argent', (
    tester,
  ) async {
    final app = await open(tester, media: [photo], saved: 3000);
    await app.tapText('Archiver');
    expect(find.textContaining(erased), findsOneWidget);
  });

  testWidgets('archiver vide et terminer préviennent aussi', (tester) async {
    final app = await open(tester, media: [photo]);
    await app.tapText('Archiver');
    expect(find.textContaining(erased), findsOneWidget);
    await app.tapText('Annuler');
    await app.tapText('Terminer le projet');
    expect(find.text(erased), findsOneWidget);
  });

  testWidgets('sans photo, rien à prévenir', (tester) async {
    final app = await open(tester);
    await app.tapText('Archiver');
    expect(find.textContaining(erased), findsNothing);
  });

  testWidgets('chaque case se lit', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, media: [photo, video]);
    expect(find.bySemanticsLabel('Photo 1 sur 2'), findsOneWidget);
    expect(find.bySemanticsLabel('Vidéo 2 sur 2'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('tout tient à 200 %', (tester) async {
    final app = await open(
      tester,
      media: [photo, video, photo],
      textScale: 2,
      size: const Size(360, 640),
    );
    await app.tap(tiles.at(1));
    expect(tester.takeException(), isNull);
  });
}
