import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/app.dart';
import 'package:milego/core/amount_field.dart';
import 'package:milego/features/home/home_screen.dart';
import 'package:milego/features/welcome/first_run.dart';
import 'package:milego/features/welcome/welcome_screen.dart';

import '../../support.dart';

void main() {
  final start = find.text('Créer mon budget');

  /// What TalkBack reads: the title, then the text.
  SemanticsFinder page(String title) =>
      find.semantics.byLabel(RegExp('^${RegExp.escape(title)}'));

  Future<void> swipe(WidgetTester tester, [double by = -200]) async {
    await tester.fling(find.byType(WelcomeScreen), Offset(by, 0), 900);
    await tester.pumpAndSettle();
  }

  /// The welcome again, from its first image.
  Future<void> replay(WidgetTester tester, {bool isReduced = false}) =>
      tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: ThemeData(),
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(360, 640),
              disableAnimations: isReduced,
            ),
            child: const _Counter(),
          ),
        ),
      );

  testWidgets('« Créer mon budget » répond dès 300 ms', (tester) async {
    await pumpApp(tester);
    await replay(tester);
    // Time starts with the first image after this one.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.tap(start);
    expect(_Counter.starts, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('tout est en place dès la première image, sans animations', (
    tester,
  ) async {
    await pumpApp(tester);
    await replay(tester, isReduced: true);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.tap(start);
    expect(_Counter.starts, 1);
  });

  testWidgets('trois pages, et on peut commencer de chacune', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    final titles = [
      "Sache ce que tu peux t'offrir, sans retarder ton projet",
      "Tape le montant, touche l'enveloppe, c'est noté",
      "Avant d'acheter, vois combien de jours ça coûte",
    ];
    for (final (i, title) in titles.indexed) {
      if (i > 0) await swipe(tester);
      for (final other in titles) {
        expect(page(other), other == title ? findsOne : findsNothing);
      }
      expect(start.hitTestable(), findsOneWidget);
    }
    await swipe(tester);
    expect(page(titles.last), findsOne);
    await swipe(tester, 200);
    expect(page(titles[1]), findsOne);
    semantics.dispose();
  });

  testWidgets("le retour de l'étape 1 garde ce qui a été tapé", (tester) async {
    final app = await pumpApp(tester);
    await app.begin();
    expect(start.hitTestable(), findsNothing);
    await app.fill('Argent disponible', '70000');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(AmountField).hitTestable(), findsNothing);
    await app.begin();
    expect(find.text('70\u202F000').hitTestable(), findsOneWidget);
    // And with the arrow on screen.
    await app.back();
    expect(start.hitTestable(), findsOneWidget);
  });

  testWidgets("« Commencer » ouvre l'accueil, même si l'écriture rate avant", (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await app.begin();
    await app.tapText('Continuer');
    await app.tapText('Loisirs');
    await app.tapText('Continuer');
    await app.tapText('Plus tard');
    await app.failWrites();
    await app.tapText('Commencer');
    expect(find.textContaining("Ce n'est pas enregistré"), findsOneWidget);
    // The green flood is gone: the button can be used again.
    expect(find.text('Commencer').hitTestable(), findsOneWidget);
    expect(find.byType(FirstRun), findsOneWidget);
  });

  for (final size in const [Size(320, 640), Size(360, 640), Size(390, 844)]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('${size.width.round()} à ${(scale * 100).round()} %', (
        tester,
      ) async {
        await pumpApp(tester, size: size, textScale: scale);
        for (var page = 0; page < 3; page++) {
          expect(tester.takeException(), isNull);
          expect(start.hitTestable(), findsOneWidget);
          await swipe(tester);
        }
        expect(find.byType(BudgetGate), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
      });
    }
  }
}

class _Counter extends StatelessWidget {
  const _Counter();

  static int starts = 0;

  @override
  Widget build(BuildContext context) {
    starts = 0;
    return WelcomeScreen(onStart: (_) => starts++);
  }
}
