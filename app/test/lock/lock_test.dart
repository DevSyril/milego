import 'package:budget_storage/budget_storage.dart';
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/lock/authenticator.dart';
import 'package:milego/lock/lock_gate.dart';

import '../support.dart';

void main() {
  final food = envelope('food', name: 'Alimentation');
  final locked = BudgetSnapshot(
    envelopes: [food],
    journal: journalWith(held: {food.pocket: 15000}),
    settings: const BudgetSettings(isLocked: true),
  );
  final home = find.text('Alimentation');
  final wall = find.text('Milego est verrouillé');

  void refuse(MemoryAuthenticator phone) => phone.answer = AuthResult.refused;

  test('une minute, ou une horloge reculée', () {
    final left = DateTime(2027, 4, 10, 12);
    bool after(Duration d) => mustLock(leftAt: left, now: left.add(d));
    expect(after(const Duration(seconds: 59)), isFalse);
    expect(after(const Duration(seconds: 60)), isTrue);
    expect(after(const Duration(seconds: -1)), isTrue);
  });

  testWidgets('au lancement, rien ne se voit ni ne se lit avant', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final app = await pumpApp(tester, snapshot: locked, phone: refuse);
    expect(app.authenticator.asked, 1);
    expect(wall, findsOneWidget);
    expect(home, findsNothing);
    final labels = <String>[];
    bool visit(SemanticsNode node) {
      labels.add(node.label);
      node.visitChildren(visit);
      return true;
    }

    visit(tester.getSemantics(find.byType(LockGate)));
    expect(labels.where((l) => l.contains('Alimentation')), isEmpty);

    app.authenticator.answer = AuthResult.success;
    await app.tapText('Déverrouiller');
    expect(home, findsOneWidget);
    expect(wall, findsNothing);
    semantics.dispose();
  });

  testWidgets('59 secondes dehors, puis 60', (tester) async {
    final app = await pumpApp(tester, snapshot: locked);
    expect(home, findsOneWidget);
    app.authenticator.answer = AuthResult.refused;
    await app.goAway(const Duration(seconds: 59));
    expect(home, findsOneWidget);
    await app.goAway(const Duration(seconds: 60));
    expect(wall, findsOneWidget);
    expect(home, findsNothing);
    // Refused once, it waits for the button.
    expect(app.authenticator.asked, 2);
  });

  testWidgets('en arrière-plan, un écran neutre', (tester) async {
    final app = await pumpApp(tester, snapshot: locked);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(home, findsNothing);
    expect(wall, findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(home, findsOneWidget);
    expect(app.authenticator.asked, 1);
  });

  testWidgets('la saisie en cours est retrouvée', (tester) async {
    final app = await pumpApp(tester, snapshot: locked);
    await app.tap(find.byTooltip('Nouvelle dépense'));
    await app.type('750');
    app.authenticator.answer = AuthResult.refused;
    await app.goAway(const Duration(minutes: 5));
    expect(find.text('750\u202FF'), findsNothing);
    // The back button must not close what is behind.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    app.authenticator.answer = AuthResult.success;
    await app.tapText('Déverrouiller');
    expect(find.text('750\u202FF'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(home, findsOneWidget);
  });

  testWidgets('la fenêtre du téléphone ne verrouille pas une seconde fois', (
    tester,
  ) async {
    final app = await pumpApp(tester, snapshot: locked, phone: refuse);
    app.authenticator
      ..answer = AuthResult.success
      ..meanwhile = () async {
        app
          ..leave()
          ..pass(const Duration(minutes: 2))
          ..comeBack();
      };
    await app.tapText('Déverrouiller');
    expect(home, findsOneWidget);
    expect(app.authenticator.asked, 2);
  });

  testWidgets('verrou du téléphone retiré : ouvert, et dit', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: locked,
      phone: (p) => p.hasLock = false,
    );
    expect(home, findsOneWidget);
    expect((await app.load()).settings.isLocked, isFalse);
    expect(find.textContaining("n'a plus de verrou"), findsOneWidget);
  });

  testWidgets('une panne garde le verrou', (tester) async {
    await pumpApp(
      tester,
      snapshot: locked,
      phone: (p) => p.answer = AuthResult.unavailable,
    );
    expect(wall, findsOneWidget);
    expect(find.textContaining('ne répond pas'), findsOneWidget);
  });

  group('réglage', () {
    final open = locked.withSettings(const BudgetSettings());
    final option = find.widgetWithText(SwitchListTile, "Verrouiller l'appli");

    testWidgets("s'active après une authentification", (tester) async {
      final app = await pumpApp(tester, snapshot: open, phone: refuse);
      expect(app.authenticator.asked, 0);
      await app.tap(find.byTooltip('Réglages'));
      await app.tap(option);
      expect((await app.load()).settings.isLocked, isFalse);
      app.authenticator.answer = AuthResult.success;
      await app.tap(option);
      expect((await app.load()).settings.isLocked, isTrue);
      expect(wall, findsNothing);
      await app.tap(option);
      expect((await app.load()).settings.isLocked, isFalse);
    });

    testWidgets('sans verrou de téléphone, inactif et expliqué', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        snapshot: open,
        phone: (p) => p.hasLock = false,
      );
      await app.tap(find.byTooltip('Réglages'));
      expect(tester.widget<SwitchListTile>(option).onChanged, isNull);
      expect(find.textContaining("Active d'abord"), findsOneWidget);
    });
  });

  testWidgets('sans verrou, rien ne change', (tester) async {
    final app = await pumpApp(
      tester,
      snapshot: locked.withSettings(const BudgetSettings()),
    );
    await app.goAway(const Duration(hours: 1));
    expect(home, findsOneWidget);
    expect(app.authenticator.asked, 0);
  });

  testWidgets('verrouillé à 200 %', (tester) async {
    await pumpApp(
      tester,
      snapshot: locked,
      phone: (p) => p.answer = AuthResult.unavailable,
      textScale: 2,
    );
  });
}
