import 'package:budget_engine/budget_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/core/today.dart';

void main() {
  testWidgets('la date suit minuit et le retour dans l\'appli', (tester) async {
    var now = DateTime(2027, 4, 30, 23, 59);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [clockProvider.overrideWithValue(() => now)],
        child: Consumer(
          builder: (_, ref, _) => Text(
            '${ref.watch(todayProvider)}',
            textDirection: TextDirection.ltr,
          ),
        ),
      ),
    );
    expect(find.text('2027-04-30'), findsOneWidget);

    now = DateTime(2027, 5, 1, 0, 0, 1);
    await tester.pump(const Duration(minutes: 2));
    await tester.pump();
    expect(find.text('2027-05-01'), findsOneWidget);

    now = DateTime(2027, 5, 4, 8);
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(find.text('2027-05-04'), findsOneWidget);
  });

  test('la date est celle de l\'horloge locale', () {
    final c = ProviderContainer.test(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2027, 1, 1, 0, 5)),
      ],
    );
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(c.read(todayProvider), Day(2027, 1, 1));
  });
}
