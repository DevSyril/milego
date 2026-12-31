import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

enum CalendarMark {
  created,
  contribution,
  withdrawal,
  milestoneReached,
  milestoneExpected,
  suspended,
  suspensionEnd,
  deadline,
  arrival,
}

final class CalendarEvent {
  const CalendarEvent(this.mark, this.text, [this.amount]);

  final CalendarMark mark;
  final String text;

  /// Negative when money left the project.
  final int? amount;
}

/// What happened to a project, and what is expected, day by day.
final class ProjectCalendarView {
  const ProjectCalendarView({
    required this.events,
    required this.suspensions,
    required this.firstMonth,
    required this.lastMonth,
  });

  final Map<Day, List<CalendarEvent>> events;
  final List<Suspension> suspensions;

  /// First days of the months there is something to see between.
  final Day firstMonth;
  final Day lastMonth;

  bool isSuspended(Day day) => suspensions.any((s) => s.contains(day));
}

Day firstOfMonth(Day day) => Day(day.year, day.month, 1);

ProjectCalendarView calendarViewOf(BudgetSnapshot s, Project p, Day today) {
  final events = <Day, List<CalendarEvent>>{};
  void add(Day day, CalendarEvent event) => (events[day] ??= []).add(event);

  add(
    p.createdOn,
    const CalendarEvent(CalendarMark.created, 'Début du projet'),
  );

  // By day, then in the order they were recorded.
  final moves = <Day, List<Movement>>{};
  for (final m in s.journal.movements) {
    if (m.to == p.pocket || m.from == p.pocket) {
      (moves[m.date] ??= []).add(m);
    }
  }
  final days = moves.keys.toList()..sort();
  for (final day in days) {
    for (final m in moves[day]!) {
      add(
        day,
        m.to == p.pocket
            ? CalendarEvent(
                CalendarMark.contribution,
                m.isRepayment ? 'Argent remis' : 'Versement',
                m.amount,
              )
            : CalendarEvent(
                CalendarMark.withdrawal,
                m.kind == MovementKind.expense ? 'Dépense' : 'Retrait',
                -m.amount,
              ),
      );
    }
  }

  /// The last time the project went past [amount], unless it is below again.
  Day? reachedOn(int amount) {
    Day? reached;
    var held = 0;
    for (final day in days) {
      for (final m in moves[day]!) {
        held += m.to == p.pocket ? m.amount : -m.amount;
      }
      reached = held < amount ? null : reached ?? day;
    }
    return reached;
  }

  final forecast = forecastProject(p, s.journal, today);
  final saved = s.journal.balance(p.pocket);
  for (final m in p.milestones) {
    if (reachedOn(m.amount) case final day?) {
      add(
        day,
        CalendarEvent(
          CalendarMark.milestoneReached,
          'Palier ${m.name} atteint',
        ),
      );
    } else if (forecast.arrivalOf(m.amount - saved) case final day?) {
      add(
        day,
        CalendarEvent(CalendarMark.milestoneExpected, 'Palier ${m.name} prévu'),
      );
    }
  }
  if (p.deadline case final day?) {
    add(day, const CalendarEvent(CalendarMark.deadline, 'Échéance'));
  }
  for (final s in p.suspensions) {
    add(
      s.start,
      const CalendarEvent(CalendarMark.suspended, 'Début de la suspension'),
    );
    // Not a return: a pause also ends it.
    add(
      s.until,
      const CalendarEvent(CalendarMark.suspensionEnd, 'Fin de la suspension'),
    );
  }
  if (reachedOn(p.target) case final day?) {
    add(day, const CalendarEvent(CalendarMark.arrival, 'Objectif atteint'));
  } else if (forecast.arrival case final day?) {
    add(day, const CalendarEvent(CalendarMark.arrival, 'Arrivée estimée'));
  }

  final all = [...events.keys, today];
  return ProjectCalendarView(
    events: events,
    suspensions: p.suspensions,
    firstMonth: firstOfMonth(all.reduce((a, b) => a < b ? a : b)),
    lastMonth: firstOfMonth(all.reduce((a, b) => a > b ? a : b)),
  );
}

/// How many weeks, from Monday, the month of [first] spreads over.
int weeksOf(Day first) {
  final length = first.addMonths(1).daysSince(first);
  return max(4, (first.weekday - 1 + length + 6) ~/ 7);
}
