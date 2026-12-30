import 'package:budget_engine/budget_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/confirm_date.dart';
import '../core/today.dart';
import 'launcher.dart';
import 'providers.dart';

/// Closes ended periods when the app opens and each time the day changes.
class PeriodKeeper extends ConsumerStatefulWidget {
  const PeriodKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PeriodKeeper> createState() => _PeriodKeeperState();
}

class _PeriodKeeperState extends ConsumerState<PeriodKeeper> {
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _close(ref.read(todayProvider));
    });
  }

  Future<void> _close(Day today) async {
    if (_asking) return;
    final repository = ref.read(repositoryProvider);
    final settings = (await repository.load()).settings;
    if (isSuspiciousJump(settings.closedThrough, today)) {
      if (!mounted) return;
      _asking = true;
      final confirmed = await confirmDate(
        context,
        today,
        reason: 'La date de ton téléphone a beaucoup avancé.',
      );
      _asking = false;
      if (!mounted) return;
      if (confirmed) await repository.closeEndedPeriods(today);
      // The day may have changed while the question was open.
      if (!mounted) return;
      final now = ref.read(todayProvider);
      if (now != today) await _close(now);
      return;
    }
    await repository.closeEndedPeriods(today);
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(todayProvider, (_, today) => _close(today))
      // An imported budget may have older periods to close.
      ..listen(
        snapshotProvider.select((s) => s.value?.settings.closedThrough),
        (before, now) {
          final today = ref.read(todayProvider);
          if (before != null && (now == null || now < today.addDays(-1))) {
            _close(today);
          }
        },
      );
    return widget.child;
  }
}
