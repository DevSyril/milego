import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

/// Days before a due date when a reserve is recalled.
const _reserveDays = [7, 1];
const _reserveHour = 9;
const _purchaseHour = 18;

/// A notification to come. Never holds an amount: it shows on a locked phone.
final class Reminder {
  const Reminder({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
  });

  final int id;

  /// In the phone's own time.
  final DateTime at;
  final String title;
  final String body;

  @override
  bool operator ==(Object other) =>
      other is Reminder &&
      other.id == id &&
      other.at == at &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode => Object.hash(id, at, title, body);
}

/// Android may show a reminder late: until then it must not be forgotten.
const _lateBy = Duration(hours: 1);

/// Everything to recall after [now], or that may be about to show.
List<Reminder> remindersOf(BudgetSnapshot s, DateTime now) {
  final all = [
    for (final r in s.reserves)
      for (final days in _reserveDays)
        (
          _at(r.due.addDays(-days), _reserveHour),
          days == 1
              ? '${r.name} arrive demain'
              : '${r.name} arrive dans $days jours',
          'Regarde où en est ta réserve.',
        ),
    for (final p in s.postponed)
      (
        _at(p.remindOn, _purchaseHour),
        p.name == null
            ? 'Ton achat remis à plus tard'
            : 'Toujours envie de ${p.name} ?',
        "Regarde si tu peux te l'offrir.",
      ),
  ];
  return [
    // Numbered before the past ones are left out, so a number keeps its
    // meaning as time goes by.
    for (final (id, (at, title, body)) in all.indexed)
      if (at.add(_lateBy).isAfter(now))
        Reminder(id: id, at: at, title: title, body: body),
  ];
}

typedef ReminderChanges = ({Set<int> cancel, List<Reminder> schedule});

/// What to tell the phone, which still has the [pending] numbers to show. A
/// late reminder is left as it is: it cannot be planned in the past.
ReminderChanges planChanges(
  List<Reminder> reminders, {
  required Set<int> pending,
  required DateTime now,
}) => (
  cancel: pending.difference({for (final r in reminders) r.id}),
  schedule: [
    for (final r in reminders)
      if (r.at.isAfter(now)) r,
  ],
);

DateTime _at(Day day, int hour) => DateTime(day.year, day.month, day.day, hour);
