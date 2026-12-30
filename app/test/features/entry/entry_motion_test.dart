import 'package:budget_storage/budget_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support.dart';

const nb = '\u202F';

void main() {
  final food = envelope('food', name: 'Alimentation');
  BudgetSnapshot budget() => BudgetSnapshot(
    envelopes: [food],
    journal: journalWith(held: {food.pocket: 30000}),
  );

  testWidgets("un chiffre tapé pendant l'arrivée de l'écran compte", (
    tester,
  ) async {
    await pumpApp(tester, snapshot: budget());
    await tester.tap(find.byTooltip('Nouvelle dépense'));
    // Flutter measures a new screen for one frame before it shows it. Then
    // comes the very first image, with the pad still below the screen.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    const two = Offset(180, 445);
    const five = Offset(180, 499);
    await tester.tapAt(two);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(five);
    await tester.pumpAndSettle();
    // Where they are once everything is still.
    expect(tester.getRect(find.text('2').last).contains(two), isTrue);
    expect(tester.getRect(find.text('5').last).contains(five), isTrue);
    expect(find.text('25${nb}F'), findsOneWidget);
  });

  testWidgets('une dépense en trois gestes, sans attendre', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final app = await pumpApp(tester, snapshot: budget());
    await tester.tap(find.byTooltip('Nouvelle dépense'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, '5').last);
    await tester.pump();
    haptics.clear();
    await tester.tap(find.text('Alimentation').last);
    await tester.pump();
    // Saved before anything moves.
    expect((await app.load()).journal.balance(food.pocket), 29995);
    await tester.pumpAndSettle();
    expect(haptics, contains('HapticFeedbackType.lightImpact'));
    expect(find.text('Annuler'), findsOneWidget);
  });
}
