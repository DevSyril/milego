import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'data/launcher.dart';
import 'data/period_keeper.dart';
import 'data/providers.dart';
import 'features/shell.dart';
import 'features/setup/recovery_screen.dart';
import 'features/setup/setup_screen.dart';
import 'reminders/reminder_keeper.dart';

class MilegoApp extends StatelessWidget {
  const MilegoApp({this.home = const LaunchGate(), super.key});

  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Milego',
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    locale: const Locale('fr'),
    supportedLocales: const [Locale('fr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: home,
  );
}

/// Opens the encrypted budget before anything else.
class LaunchGate extends ConsumerWidget {
  const LaunchGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(launchProvider)) {
        AsyncValue(isLoading: true) => const _Opening(),
        AsyncValue(value: LaunchReady()) => const ReminderKeeper(
          child: BudgetGate(),
        ),
        AsyncValue(value: LaunchUnreadable()) => const RecoveryScreen(
          OpeningProblem.unreadable,
        ),
        AsyncValue(value: LaunchVaultFailure()) => const RecoveryScreen(
          OpeningProblem.vault,
        ),
        AsyncValue(error: StorageException()) => const RecoveryScreen(
          OpeningProblem.storage,
        ),
        _ => const RecoveryScreen(OpeningProblem.vault),
      };
}

/// Shows the setup until there is a budget.
class BudgetGate extends ConsumerWidget {
  const BudgetGate({super.key});

  static bool _isEmpty(BudgetSnapshot s) =>
      s.journal.movements.isEmpty &&
      s.envelopes.isEmpty &&
      s.archivedEnvelopes.isEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(
    snapshotProvider,
  )) {
    AsyncValue(:final value?) =>
      _isEmpty(value)
          ? const SetupScreen()
          : const PeriodKeeper(child: Shell()),
    AsyncValue(hasError: true) => const RecoveryScreen(OpeningProblem.storage),
    _ => const _Opening(),
  };
}

class _Opening extends StatelessWidget {
  const _Opening();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
