import 'package:budget_storage/budget_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/today.dart';
import '../data/providers.dart';
import 'reminder_plan.dart';
import 'reminder_scheduler.dart';

/// Keeps the planned notifications in step with the budget.
class ReminderKeeper extends ConsumerStatefulWidget {
  const ReminderKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ReminderKeeper> createState() => _ReminderKeeperState();
}

final permissionRequestProvider = NotifierProvider<PermissionRequest, bool>(
  PermissionRequest.new,
);

/// Asks for the permission at the next change, if there is something to
/// recall.
class PermissionRequest extends Notifier<bool> {
  @override
  bool build() => false;

  void make() => state = true;
  void close() => state = false;
}

class _ReminderKeeperState extends ConsumerState<ReminderKeeper> {
  /// What the phone knows. Null until it is told, or when telling failed.
  List<Reminder>? _planned;

  /// Whether the budget had anything to recall. Null when it just opened.
  bool? _hadReminders;

  /// Whether the permission is still to be asked.
  bool _mustAsk = false;
  Future<void> _last = Future.value();

  void _sync() {
    final s = ref.read(snapshotProvider).value;
    if (s == null) return;
    final reminders = remindersOf(s, ref.read(clockProvider)());
    final isWorthAsking = reminders.any((r) => r.asksPermission);
    if (_hadReminders == false && isWorthAsking) _mustAsk = true;
    if (ref.read(permissionRequestProvider)) _mustAsk = true;
    if (!isWorthAsking) _mustAsk = false;
    _hadReminders = isWorthAsking;
    final scheduler = ref.read(reminderSchedulerProvider);
    // One at a time, or an old list could land after a new one.
    _last = _last.then((_) => _send(scheduler, reminders));
  }

  Future<void> _send(
    ReminderScheduler scheduler,
    List<Reminder> reminders,
  ) async {
    // The budget matters more than its reminders, which the app shows too.
    try {
      if (!listEquals(reminders, _planned)) {
        _planned = null;
        await scheduler.replaceAll(reminders);
        _planned = reminders;
      }
      if (_mustAsk) {
        await scheduler.askPermission();
        _mustAsk = false;
        if (mounted) ref.read(permissionRequestProvider.notifier).close();
      }
    } on Object {
      return;
    }
  }

  @override
  void initState() {
    super.initState();
    ref
      ..listenManual<AsyncValue<BudgetSnapshot>>(
        snapshotProvider,
        (_, _) => _sync(),
        fireImmediately: true,
      )
      ..listenManual(todayProvider, (_, _) => _sync());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
