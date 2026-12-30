import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/amount_pad.dart';

void main() {
  late int value;
  Future<void> pump(WidgetTester tester, int start) async {
    value = start;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, setState) => AmountPad(
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('saisie et correction', (tester) async {
    await pump(tester, 0);
    for (final (key, expected) in [
      ('0', 0),
      ('1', 1),
      ('2', 12),
      ('000', 12000),
    ]) {
      await tester.tap(find.text(key));
      await tester.pump();
      expect(value, expected);
    }
    await tester.tap(find.bySemanticsLabel('Effacer un chiffre'));
    expect(value, 1200);
  });

  testWidgets('un chiffre en trop est ignoré', (tester) async {
    await pump(tester, maxAmount);
    await tester.tap(find.text('1'));
    await tester.tap(find.text('000'));
    expect(value, maxAmount);
  });
}
