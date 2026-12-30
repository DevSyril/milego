import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support.dart';

const nb = '\u202F';

void main() {
  final food = envelope('food', name: 'Alimentation');
  BudgetSnapshot budget() => BudgetSnapshot(
    envelopes: [food],
    journal: journalWith(held: {food.pocket: 15000}),
  );

  testWidgets('le jour de début change le rythme', (tester) async {
    final app = await pumpApp(tester, snapshot: budget());
    // 21 days left until 30 April.
    expect(find.text('700${nb}F/jour'), findsOneWidget);
    await app.tap(find.byTooltip('Réglages'));
    await app.tap(find.byType(DropdownButtonFormField<int>));
    await tester.scrollUntilVisible(
      find.text('Le 25'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await app.tap(find.text('Le 25').last);
    expect((await app.load()).settings.startDay, 25);
    await app.tap(find.byType(BackButton));
    // 15 days left until 24 April.
    expect(find.text('1${nb}000${nb}F/jour'), findsOneWidget);
  });

  testWidgets('tout supprimer demande le mot exact', (tester) async {
    final app = await pumpApp(tester, snapshot: budget(), textScale: 2);
    await app.tap(find.byTooltip('Réglages'));
    await app.tapText('Tout supprimer');
    final field = find.widgetWithText(TextField, 'Écris SUPPRIMER');
    await tester.enterText(field, 'supprime');
    await tester.pumpAndSettle();
    expect(isEnabled(tester, 'Supprimer mes données'), isFalse);
    await tester.enterText(field, 'SUPPRIMER');
    await tester.pumpAndSettle();
    await app.tapText('Supprimer mes données');
    final s = await app.load();
    expect(s.envelopes, isEmpty);
    expect(s.journal.movements, isEmpty);
    await app.begin();
    expect(find.textContaining("Combien d'argent as-"), findsOneWidget);
  });
}
