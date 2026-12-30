import 'day.dart';

enum PocketKind { unallocated, envelope, reserve, project }

/// A place where money sits inside the budget.
final class Pocket {
  const Pocket._(this.kind, this.id);
  const Pocket.envelope(String id) : this._(PocketKind.envelope, id);
  const Pocket.reserve(String id) : this._(PocketKind.reserve, id);
  const Pocket.project(String id) : this._(PocketKind.project, id);

  static const unallocated = Pocket._(PocketKind.unallocated, '');

  final PocketKind kind;
  final String id;

  @override
  bool operator ==(Object other) =>
      other is Pocket && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);

  @override
  String toString() => id.isEmpty ? kind.name : '${kind.name}:$id';
}

/// [allocation] shares out an income, while [transfer] is a one-time move the
/// user makes. [closing] moves the money left at the end of a period.
enum MovementKind {
  opening,
  income,
  allocation,
  expense,
  transfer,
  adjustment,
  closing,
}

/// Money moving between pockets, or in and out of the budget.
final class Movement {
  Movement({
    required this.id,
    required this.kind,
    required this.date,
    required this.amount,
    this.from,
    this.to,
    this.note,
    this.fundsFrom,
    this.isRepayment = false,
    String? operationId,
  }) : operationId = operationId ?? id {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be positive');
    }
    if (from == to) {
      throw ArgumentError('A movement needs two different ends');
    }
    final endsMatchKind = switch (kind) {
      MovementKind.opening || MovementKind.income => from == null && to != null,
      MovementKind.expense => from != null && to == null,
      MovementKind.allocation ||
      MovementKind.transfer ||
      MovementKind.closing =>
        from != null && to != null,
      MovementKind.adjustment => (from == null) != (to == null),
    };
    if (!endsMatchKind) {
      throw ArgumentError('Wrong pockets for a movement of kind ${kind.name}');
    }
    if (fundsFrom != null && fundsFrom! < date) {
      throw ArgumentError('A movement cannot fund a past day');
    }
  }

  final String id;
  final MovementKind kind;
  final Day date;

  /// Whole CFA francs, always positive.
  final int amount;

  /// Null when the money enters the budget.
  final Pocket? from;

  /// Null when the money leaves the budget.
  final Pocket? to;
  final String? note;

  /// First day of the budget month this money is meant for, when it arrived
  /// before that month started.
  final Day? fundsFrom;

  /// Money put back into the project after a withdrawal.
  final bool isRepayment;

  Day get fundedOn => fundsFrom ?? date;

  /// Shared by the movements of one user action, so they are undone together.
  final String operationId;
}

/// The immutable list of movements every balance is derived from.
final class Journal {
  Journal(Iterable<Movement> movements)
      : movements = List.unmodifiable(movements) {
    final ids = <String>{};
    for (final m in this.movements) {
      if (!ids.add(m.id)) throw ArgumentError('Duplicate movement id: ${m.id}');
    }
  }

  final List<Movement> movements;

  Journal adding(Iterable<Movement> added) => Journal([...movements, ...added]);

  Journal replacing(Movement replacement) {
    _requireId(replacement.id);
    return Journal(
        movements.map((m) => m.id == replacement.id ? replacement : m));
  }

  Journal removing(String id) {
    _requireId(id);
    return Journal(movements.where((m) => m.id != id));
  }

  /// Undoes a whole user action, such as a purchase and its transfers.
  Journal removingOperation(String operationId) {
    final kept = movements.where((m) => m.operationId != operationId).toList();
    if (kept.length == movements.length) {
      throw ArgumentError('Unknown operation id: $operationId');
    }
    return Journal(kept);
  }

  /// Money that entered the budget minus money that left it.
  int get total => _sum(
      (m) => (m.from == null ? m.amount : 0) - (m.to == null ? m.amount : 0));

  /// Balance of [p] at the end of [asOf], or over the whole journal.
  int balance(Pocket p, {Day? asOf}) => _sum((m) {
        if (asOf != null && m.date > asOf) return 0;
        return (m.to == p ? m.amount : 0) - (m.from == p ? m.amount : 0);
      });

  int spent(Pocket p, Period period) =>
      _expenses(p, period).fold(0, (sum, m) => sum + m.amount);

  int expenseCount(Pocket p, Period period) => _expenses(p, period).length;

  /// Transfers received from the unallocated pocket minus transfers given
  /// back to it. With [anySource], everything that came in minus everything
  /// that went out, expenses excepted.
  int funded(Pocket p, Period period, {bool anySource = false}) => _sum((m) {
        if (!period.contains(m.fundedOn) || m.kind == MovementKind.expense) {
          return 0;
        }
        final other = m.to == p ? m.from : m.to;
        if (!anySource &&
            (other != Pocket.unallocated ||
                (m.kind != MovementKind.transfer &&
                    m.kind != MovementKind.allocation))) {
          return 0;
        }
        return (m.to == p ? m.amount : 0) - (m.from == p ? m.amount : 0);
      });

  /// Money of one of [kinds] that came from the unallocated pocket, without
  /// repayments and whatever left [p] since.
  int received(Pocket p, Period period, Set<MovementKind> kinds) =>
      _sum((m) => kinds.contains(m.kind) &&
              m.to == p &&
              m.from == Pocket.unallocated &&
              !m.isRepayment &&
              period.contains(m.fundedOn)
          ? m.amount
          : 0);

  /// Money allocated to [p] for a day after [horizon].
  int heldAfter(Pocket p, Day horizon, {required Day asOf}) =>
      _sum((m) => m.kind == MovementKind.allocation &&
              m.to == p &&
              m.date <= asOf &&
              m.fundedOn > horizon
          ? m.amount
          : 0);

  Iterable<Movement> _expenses(Pocket p, Period period) =>
      movements.where((m) =>
          m.kind == MovementKind.expense &&
          m.from == p &&
          period.contains(m.date));

  int _sum(int Function(Movement) value) =>
      movements.fold(0, (sum, m) => sum + value(m));

  void _requireId(String id) {
    if (!movements.any((m) => m.id == id)) {
      throw ArgumentError('Unknown movement id: $id');
    }
  }
}
