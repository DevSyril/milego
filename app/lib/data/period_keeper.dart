import 'package:budget_engine/budget_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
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
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(
            'Nous sommes bien le ${formatDate(today, today: _never)} ?',
          ),
          content: const Text(
            'La date de ton téléphone a beaucoup avancé. Si elle est fausse, '
            "corrige-la avant de continuer : les mois passés se clôturent "
            "d'après elle.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Non'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Oui'),
            ),
          ],
        ),
      );
      _asking = false;
      if (!mounted) return;
      if (confirmed == true) await repository.closeEndedPeriods(today);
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

/// Forces the year to be written.
final _never = Day(1, 1, 1);
