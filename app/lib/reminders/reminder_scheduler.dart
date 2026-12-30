import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/today.dart';
import 'reminder_plan.dart';

abstract interface class ReminderScheduler {
  Future<void> askPermission();

  /// Forgets the reminders planned before.
  Future<void> replaceAll(List<Reminder> reminders);
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => AndroidReminderScheduler(ref.watch(clockProvider)),
);

final class AndroidReminderScheduler implements ReminderScheduler {
  AndroidReminderScheduler(this._now);

  final DateTime Function() _now;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _isReady = false;

  Future<void> _prepare() async {
    if (_isReady) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );
    _isReady = true;
  }

  @override
  Future<void> askPermission() async {
    await _prepare();
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    await _prepare();
    // Without anything to recall, what is still displayed is out of date too.
    if (reminders.isEmpty) return _plugin.cancelAll();
    final pending = await _plugin.pendingNotificationRequests();
    final changes = planChanges(
      reminders,
      pending: {for (final p in pending) p.id},
      now: _now(),
    );
    for (final id in changes.cancel) {
      await _plugin.cancel(id: id);
    }
    for (final r in changes.schedule) {
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        // The same instant, whatever the zone: no zone database is needed.
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'reminders',
            'Rappels',
            channelDescription: 'Réserves à venir et achats remis à plus tard',
            visibility: NotificationVisibility.private,
          ),
        ),
      );
    }
  }
}
