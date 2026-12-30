import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'data/launcher.dart';
import 'data/period_keeper.dart';
import 'data/providers.dart';
import 'features/opening/curtain.dart';
import 'features/opening/flood.dart';
import 'features/shell.dart';
import 'features/setup/recovery_screen.dart';
import 'features/welcome/first_run.dart';
import 'lock/lock_gate.dart';
import 'reminders/reminder_keeper.dart';

class MilegoApp extends StatelessWidget {
  const MilegoApp({this.home = const LaunchGate(), super.key});

  final Widget home;

  @override
  Widget build(BuildContext context) => BackGuard(
    child: MaterialApp(
      title: 'Milego',
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (_, app) => Curtain(child: LockGate(child: app!)),
      home: home,
    ),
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
        AsyncValue(value: LaunchUnreadable()) => const _Problem(
          OpeningProblem.unreadable,
        ),
        AsyncValue(value: LaunchVaultFailure()) => const _Problem(
          OpeningProblem.vault,
        ),
        AsyncValue(error: StorageException()) => const _Problem(
          OpeningProblem.storage,
        ),
        _ => const _Problem(OpeningProblem.vault),
      };
}

/// Shows the setup until there is a budget.
class BudgetGate extends ConsumerWidget {
  const BudgetGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(snapshotProvider)) {
        AsyncValue(:final value?) =>
          isEmptyBudget(value)
              // Two keys: the curtain must hear of the second scene too.
              ? const OpensCurtain(
                  Scene.welcome,
                  key: ValueKey(Scene.welcome),
                  child: FirstRun(),
                )
              : const OpensCurtain(
                  Scene.home,
                  key: ValueKey(Scene.home),
                  child: PeriodKeeper(child: Shell()),
                ),
        AsyncValue(hasError: true) => const _Problem(OpeningProblem.storage),
        _ => const _Opening(),
      };
}

class _Problem extends StatelessWidget {
  const _Problem(this.problem);

  final OpeningProblem problem;

  @override
  Widget build(BuildContext context) =>
      OpensCurtain(Scene.problem, child: RecoveryScreen(problem));
}

/// Behind the curtain at launch, alone when the budget is opened again.
class _Opening extends StatelessWidget {
  const _Opening();

  @override
  Widget build(BuildContext context) =>
      Semantics(label: 'Ouverture', child: const Flood());
}
