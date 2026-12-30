import 'dart:math';

import 'day.dart';
import 'journal.dart';
import 'models.dart';

/// What the reserve needs in the current budget month, rounded up.
///
/// It starts from the balance before the month began: using the current
/// balance would lower the share after each deposit and ask for more.
int reserveMonthlyShare(Reserve r, Journal j, Day today, int startDay) {
  final month = budgetMonthOf(today, startDay);
  final eve = month.start.addDays(-1);
  final before =
      j.balance(r.pocket, asOf: eve) - j.heldAfter(r.pocket, eve, asOf: eve);
  final missing = max(0, r.target - before);
  final months = budgetMonthsUntil(today, r.due, startDay);
  return (missing + months - 1) ~/ months;
}

/// The part of the monthly share not paid in yet.
int reserveDue(Reserve r, Journal j, Day today, int startDay) {
  final month = budgetMonthOf(today, startDay);
  final paid = j.funded(r.pocket, month, anySource: true);
  return max(0, reserveMonthlyShare(r, j, today, startDay) - paid);
}
