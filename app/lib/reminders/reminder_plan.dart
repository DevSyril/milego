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

/// Everything to recall after [now].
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
  var id = 0;
  return [
    for (final (at, title, body) in all)
      if (at.isAfter(now)) Reminder(id: id++, at: at, title: title, body: body),
  ];
}

DateTime _at(Day day, int hour) => DateTime(day.year, day.month, day.day, hour);
