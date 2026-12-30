import 'package:budget_engine/budget_engine.dart' show Day;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../coach/coach_card.dart';
import 'checkup_screen.dart';
import 'checkup_view.dart';

/// The day the user answered "tomorrow".
final _skippedOnProvider = NotifierProvider<_SkippedOn, Day?>(_SkippedOn.new);

class _SkippedOn extends Notifier<Day?> {
  @override
  Day? build() => null;

  void skip(Day today) => state = today;
}

/// Proposes the weekly check when it is time.
class CheckupCard extends ConsumerWidget {
  const CheckupCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(snapshotProvider).value;
    final today = ref.watch(todayProvider);
    if (s == null ||
        ref.watch(_skippedOnProvider) == today ||
        !isCheckupDue(s, today)) {
      return const SizedBox.shrink();
    }
    return CoachPanel(
      isReminder: true,
      title: 'Faire le point',
      text:
          "Compte l'argent que tu as vraiment. Les oublis se rattrapent "
          "d'un coup.",
      actions: [
        TextButton(
          onPressed: () => ref.read(_skippedOnProvider.notifier).skip(today),
          child: const Text('Demain'),
        ),
        OutlinedButton(
          onPressed: () => openScreen(context, const CheckupScreen()),
          child: const Text('Compter'),
        ),
      ],
    );
  }
}
