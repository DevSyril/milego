import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../../core/money.dart';

final class ReserveLine {
  const ReserveLine({
    required this.reserve,
    required this.saved,
    required this.share,
    required this.due,
    required this.daysLeft,
  });

  final Reserve reserve;

  /// Negative when an income that fed it was removed.
  final int saved;

  /// Per month, until the due date.
  final int share;

  /// What is still to put aside this month.
  final int due;

  /// Negative once the due date has passed.
  final int daysLeft;

  bool get isComplete => saved >= reserve.target;
  bool get isPast => daysLeft < 0;

  String get summary {
    if (isComplete) return 'Prête · ${formatFrancs(saved)}';
    final progress =
        '${formatFrancs(saved)} sur ${formatFrancs(reserve.target)}';
    if (!isPast && share == 0) {
      return '$progress · Prochaine part le mois prochain';
    }
    return isPast
        ? '$progress · Échéance passée'
        : '$progress · ${formatFrancs(share)} par mois';
  }
}

ReserveLine reserveLineOf(BudgetSnapshot s, Reserve r, Day today) {
  final startDay = s.settings.startDay;
  final saved = s.journal.balance(r.pocket);
  return ReserveLine(
    reserve: r,
    saved: saved,
    share: reserveMonthlyShare(r, s.journal, today, startDay),
    // Never more than what is missing, whatever was withdrawn this month.
    due: min(
      reserveDue(r, s.journal, today, startDay),
      max(0, r.target - saved),
    ),
    daysLeft: r.due.daysSince(today),
  );
}

/// The reserve as it was before [removed], when that is its last payment and
/// it moved the due date. Null otherwise.
Reserve? reserveBefore(BudgetSnapshot s, List<Movement> removed) {
  final payment = removed
      .where(
        (m) =>
            m.kind == MovementKind.expense &&
            m.from?.kind == PocketKind.reserve,
      )
      .firstOrNull;
  if (payment == null) return null;
  final last = s.journal.movements.lastWhere(
    (m) => m.kind == MovementKind.expense && m.from == payment.from,
  );
  if (last.id != payment.id) return null;
  return s.reserves
      .where((r) => r.pocket == payment.from)
      .firstOrNull
      ?.previous();
}
