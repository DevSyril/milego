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

enum MovementKind { opening, income, expense, transfer, adjustment }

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
  }) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be positive');
    }
    if (from == to) {
      throw ArgumentError('A movement needs two different ends');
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

  Journal adding(Iterable<Movement> added) =>
      Journal([...movements, ...added]);

  Journal replacing(Movement replacement) {
    _requireId(replacement.id);
    return Journal(
        movements.map((m) => m.id == replacement.id ? replacement : m));
  }

  Journal removing(String id) {
    _requireId(id);
    return Journal(movements.where((m) => m.id != id));
  }

  /// Money that entered the budget minus money that left it.
  int get total => _sum((m) =>
      (m.from == null ? m.amount : 0) - (m.to == null ? m.amount : 0));

  /// Balance of [p] at the end of [asOf], or over the whole journal.
  int balance(Pocket p, {Day? asOf}) => _sum((m) {
        if (asOf != null && m.date > asOf) return 0;
        return (m.to == p ? m.amount : 0) - (m.from == p ? m.amount : 0);
      });

  int spent(Pocket p, Period period) =>
      _expenses(p, period).fold(0, (sum, m) => sum + m.amount);

  int expenseCount(Pocket p, Period period) => _expenses(p, period).length;

  /// Transfers received from the unallocated pocket (from any pocket when
  /// [anySource]), minus transfers given back to the unallocated pocket.
  int funded(Pocket p, Period period, {bool anySource = false}) => _sum((m) {
        if (m.kind != MovementKind.transfer || !period.contains(m.date)) {
          return 0;
        }
        if (m.to == p && (anySource || m.from == Pocket.unallocated)) {
          return m.amount;
        }
        return m.from == p && m.to == Pocket.unallocated ? -m.amount : 0;
      });

  Iterable<Movement> _expenses(Pocket p, Period period) => movements.where(
      (m) =>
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
