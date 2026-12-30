import 'package:budget_engine/budget_engine.dart';
import 'package:drift/drift.dart';

import 'database.dart';
import 'mappers.dart';
import 'snapshot.dart';

/// Reads and writes the budget. Every write is all or nothing.
final class BudgetRepository {
  BudgetRepository(this._db);

  final BudgetDatabase _db;

  Future<BudgetSnapshot> load() => _db.transaction(() async {
    final movements = await (_db.select(
      _db.movements,
    )..orderBy([(t) => OrderingTerm(expression: t.seq)])).get();
    final envelopes =
        await (_db.select(_db.envelopes)..orderBy([
              (t) => OrderingTerm(expression: t.position),
              (t) => OrderingTerm(expression: t.id),
            ]))
            .get();
    final reserves =
        await (_db.select(_db.reserves)..orderBy([
              (t) => OrderingTerm(expression: t.due),
              (t) => OrderingTerm(expression: t.id),
            ]))
            .get();
    final projects =
        await (_db.select(_db.projects)..orderBy([
              (t) => OrderingTerm(expression: t.createdOn),
              (t) => OrderingTerm(expression: t.id),
            ]))
            .get();
    final milestones = await (_db.select(
      _db.milestones,
    )..orderBy([(t) => OrderingTerm(expression: t.position)])).get();
    final challenges =
        await (_db.select(_db.challenges)..orderBy([
              (t) => OrderingTerm(expression: t.weekStart),
              (t) => OrderingTerm(expression: t.envelopeId),
            ]))
            .get();
    final refusals = await (_db.select(
      _db.adviceRefusals,
    )..orderBy([(t) => OrderingTerm(expression: t.key)])).get();
    final settings = await _db.select(_db.settings).getSingleOrNull();

    return BudgetSnapshot(
      journal: Journal(movements.map(movementFrom)),
      envelopes: [
        for (final r in envelopes)
          if (!r.archived) envelopeFrom(r),
      ],
      archivedEnvelopes: [
        for (final r in envelopes)
          if (r.archived) envelopeFrom(r),
      ],
      reserves: [
        for (final r in reserves)
          if (!r.archived) reserveFrom(r),
      ],
      archivedReserves: [
        for (final r in reserves)
          if (r.archived) reserveFrom(r),
      ],
      projects: [
        for (final r in projects)
          projectFrom(r, [
            for (final m in milestones)
              if (m.projectId == r.id) m,
          ]),
      ],
      challenges: [for (final r in challenges) challengeFrom(r)],
      refusedAdvice: {for (final r in refusals) r.key: Day.parse(r.refusedOn)},
      settings: settingsFrom(settings),
    );
  });

  /// The current state, then the new one after each committed change.
  Stream<BudgetSnapshot> watch() => _db
      .customSelect('SELECT 1', readsFrom: _db.allTables.toSet())
      .watch()
      .asyncMap((_) => load());

  Future<void> record(List<Movement> movements) => _db.transaction(
    () => _db.batch(
      (b) => b.insertAll(_db.movements, movements.map(movementRow)),
    ),
  );

  Future<void> replaceMovement(Movement m) async {
    final changed = await (_db.update(
      _db.movements,
    )..where((t) => t.id.equals(m.id))).write(movementRow(m));
    if (changed == 0) throw ArgumentError('Unknown movement id: ${m.id}');
  }

  /// Removes every movement of one user action.
  Future<void> undoOperation(String operationId) async {
    final removed = await (_db.delete(
      _db.movements,
    )..where((t) => t.operationId.equals(operationId))).go();
    if (removed == 0) throw ArgumentError('Unknown operation id: $operationId');
  }
}
