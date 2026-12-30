import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/art.dart';
import 'package:milego/core/milego_colors.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/core/money.dart';
import 'package:milego/core/theme.dart';

double _contrast(Color front, Color back) {
  final a = Color.alphaBlend(front, back).computeLuminance();
  final b = back.computeLuminance();
  return (max(a, b) + .05) / (min(a, b) + .05);
}

void main() {
  for (final c in [MilegoColors.light, MilegoColors.dark]) {
    const palm = MilegoColors.palm;
    final tints = [c.mint, c.lilac, c.mango];

    test('textes lisibles, thème ${c.brightness.name}', () {
      final pairs = [
        for (final back in [c.ground, c.surface]) ...[
          (c.ink, back),
          (c.softInk, back),
          (c.action, back),
          (c.error, back),
        ],
        (c.softInk, c.sunken),
        (c.softInk, c.paper),
        (c.error, c.sunken),
        (c.error, c.paper),
        (MilegoColors.onPalm, palm),
        (MilegoColors.softOnPalm, palm),
        (c.onAction, c.action),
        (c.onMint, c.mint),
        (c.onError, c.error),
        (c.ink, c.sunken),
        for (final tint in tints) ...[(c.tintInk, tint), (c.softTintInk, tint)],
        (Colors.white, c.question),
        (c.onMessage, c.message),
        (c.messageAction, c.message),
        // A chosen chip.
        (c.ground, c.ink),
      ];
      for (final (front, back) in pairs) {
        expect(
          _contrast(front, back),
          greaterThanOrEqualTo(4.5),
          reason: '$front sur $back',
        );
      }
    });

    test('dessins visibles, thème ${c.brightness.name}', () {
      final pairs = [
        (MilegoColors.claspOnPalm, palm),
        (MilegoColors.futureOnPalm, palm),
        for (final back in [c.mango, c.lilac]) ...[
          (c.clasp, back),
          (c.envelopeShare, back),
        ],
        (c.control, c.surface),
        (c.control, c.ground),
      ];
      for (final (front, back) in pairs) {
        expect(
          // As the design document gives them, to one decimal.
          (_contrast(front, back) * 10).round() / 10,
          greaterThanOrEqualTo(3),
          reason: '$front sur $back',
        );
      }
    });
  }

  test('des montants aussi longs ont la même largeur', () {
    final text = buildTheme(Brightness.light).textTheme;
    for (final style in [text.displayMedium!, text.titleMedium!]) {
      double width(int amount) {
        final painter = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(text: formatFrancs(amount), style: style),
        )..layout();
        addTearDown(painter.dispose);
        return painter.width;
      }

      expect(style.fontFamily, 'Outfit');
      expect(width(11111), width(99999));
      expect(width(48000), width(99999));
    }
  });

  test('chaque enveloppe a son objet', () {
    for (final (name, art) in [
      ('Alimentation', Art.food),
      ('Le marché', Art.food),
      ('Transport', Art.transport),
      ('Zem', Art.transport),
      ('Loyer', Art.rent),
      ('Santé', Art.health),
      ('MÉDICAMENTS', Art.health),
      ('Communication', Art.phone),
      ('Famille', Art.family),
      ('Loisirs', Art.fun),
      ('Sorties', Art.fun),
      ('Cadeaux', Art.other),
      // Only the start of a word counts.
      ('Aéroport', Art.other),
      ('Démarches', Art.other),
      ('', Art.other),
    ]) {
      expect(artOf(name), art, reason: name);
    }
  });

  test('les licences des polices sont jointes', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerLicences();
    final packages = await LicenseRegistry.licenses
        .expand((l) => l.packages)
        .toSet();
    expect(packages, containsAll(['Outfit', 'Lucide']));
  });

  testWidgets('les icônes sont dessinées au milieu de leur case', (
    tester,
  ) async {
    const key = ValueKey('icon');
    await tester.pumpWidget(
      const Center(
        child: RepaintBoundary(
          key: key,
          child: Icon(
            MilegoIcons.chevronRight,
            size: 100,
            color: Color(0xFFFFFFFF),
            textDirection: TextDirection.ltr,
          ),
        ),
      ),
    );
    final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
    final middle = await tester.runAsync(() async {
      final image = await box.toImage();
      final pixels = (await image.toByteData())!;
      final inked = [
        for (var x = 0; x < image.width; x++)
          for (var y = 0; y < image.height; y++)
            if (pixels.getUint8((y * image.width + x) * 4 + 3) > 128) x,
      ]..sort();
      return (inked.first + inked.last) / 2;
    });
    expect(middle, closeTo(50, 2));
  });
}
