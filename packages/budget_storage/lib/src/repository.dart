import 'package:budget_engine/budget_engine.dart'
    hide payReserve, settleChallenge;
import 'package:budget_engine/budget_engine.dart' as engine show payReserve;
import 'package:drift/drift.dart';

import 'database.dart';
import 'exceptions.dart';
import 'mappers.dart';
import 'snapshot.dart';

/// Reads and writes the budget. Every write is all or nothing.
final class BudgetRepository {
  BudgetRepository(this._db);

  final BudgetDatabase _db;

  Future<BudgetSnapshot> load() => _transaction(() async {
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
    final suspensions = await _db.select(_db.suspensions).get();
    final media =
        await (_db.select(_db.projectMediaItems)..orderBy([
              (t) => OrderingTerm(expression: t.projectId),
              (t) => OrderingTerm(expression: t.position),
              (t) => OrderingTerm(expression: t.id),
            ]))
            .get();
    final challenges =
        await (_db.select(_db.challenges)..orderBy([
              (t) => OrderingTerm(expression: t.weekStart),
              (t) => OrderingTerm(expression: t.envelopeId),
            ]))
            .get();
    final refusals = await (_db.select(
      _db.adviceRefusals,
    )..orderBy([(t) => OrderingTerm(expression: t.key)])).get();
    final postponed =
        await (_db.select(_db.postponedPurchases)..orderBy([
              (t) => OrderingTerm(expression: t.remindOn),
              (t) => OrderingTerm(expression: t.id),
            ]))
            .get();
    final usage = await (_db.select(
      _db.usageEvents,
    )..orderBy([(t) => OrderingTerm(expression: t.seq)])).get();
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
          projectFrom(
            r,
            [
              for (final m in milestones)
                if (m.projectId == r.id) m,
            ],
            [
              for (final s in suspensions)
                if (s.projectId == r.id) s,
            ],
          ),
      ],
      media: media.map(mediaFrom).toList(),
      challenges: [for (final r in challenges) challengeFrom(r)],
      refusedAdvice: {for (final r in refusals) r.key: Day.parse(r.refusedOn)},
      postponed: [for (final r in postponed) postponedFrom(r)],
      usage: [for (final r in usage) usageFrom(r)],
      settings: settingsFrom(settings),
    );
  });

  /// The current state, then the new one after each committed change.
  Stream<BudgetSnapshot> watch() => _db
      .customSelect('SELECT 1', readsFrom: _db.allTables.toSet())
      .watch()
      .asyncMap((_) => load());

  Future<void> record(List<Movement> movements) => _transaction(
    () => _db.batch(
      (b) => b.insertAll(_db.movements, movements.map(movementRow)),
    ),
  );

  /// Records an expense, and takes back from the closings of its period what
  /// they should not have moved.
  Future<List<ClosingCorrection>> recordExpense(Movement expense) =>
      _transaction(() async {
        final corrections = correctClosings(expense, (await load()).journal);
        for (final c in corrections) {
          final after = c.after;
          if (after != null) {
            await replaceMovement(after);
          } else {
            await (_db.delete(
              _db.movements,
            )..where((t) => t.id.equals(c.before.id))).go();
          }
        }
        await record([expense]);
        return corrections;
      });

  /// Creates a whole new budget at once.
  Future<void> startBudget({
    required List<Movement> movements,
    required List<Envelope> envelopes,
    Project? project,
  }) => _transaction(() async {
    await _db.batch((b) {
      b.insertAll(_db.movements, movements.map(movementRow));
      b.insertAll(_db.envelopes, envelopes.map(envelopeRow));
    });
    if (project != null) await saveProject(project);
  });

  Future<void> replaceMovement(Movement m) => _transaction(() async {
    final changed = await (_db.update(
      _db.movements,
    )..where((t) => t.id.equals(m.id))).write(movementRow(m));
    if (changed == 0) throw ArgumentError('Unknown movement id: ${m.id}');
    await _reopenNonEmpty();
  });

  /// Removes every movement of one user action.
  ///
  /// Undoing the payment of a repeating reserve does not bring its previous
  /// due date back: use [revert] with the previous [Reserve] for that.
  Future<void> undoOperation(String operationId) => _transaction(() async {
    final removed = await (_db.delete(
      _db.movements,
    )..where((t) => t.operationId.equals(operationId))).go();
    if (removed == 0) throw ArgumentError('Unknown operation id: $operationId');
    await _reopenNonEmpty();
  });

  /// Takes back a whole user action at once: removes the operations of
  /// [undo], then puts back [restore] and the previous state of [replace],
  /// [reserve], [project] and [postponed], the active [challenge], and the
  /// [closings] an expense had corrected.
  Future<void> revert({
    List<String> undo = const [],
    List<Movement> restore = const [],
    Movement? replace,
    Reserve? reserve,
    Project? project,
    PostponedPurchase? postponed,
    Challenge? challenge,
    List<Movement> closings = const [],
  }) => _transaction(() async {
    for (final id in undo) {
      await undoOperation(id);
    }
    for (final m in closings) {
      await (_db.delete(_db.movements)..where((t) => t.id.equals(m.id))).go();
    }
    await record(closings);
    await record(restore);
    if (replace != null) await replaceMovement(replace);
    if (reserve != null) await saveReserve(reserve);
    // As it was: the main project is main again.
    if (project != null) await _putProject(project);
    if (postponed != null) await postpone(postponed);
    if (challenge != null) {
      await saveChallenge(challenge, ChallengeState.active);
    }
  });

  /// Creates or replaces an active envelope.
  Future<void> saveEnvelope(Envelope e) => _transaction(
    () => _db.into(_db.envelopes).insertOnConflictUpdate(envelopeRow(e)),
  );

  /// Hides an empty envelope and ends its challenge. History keeps its name.
  Future<void> archiveEnvelope(String id) => _transaction(() async {
    await _requireEmpty(Pocket.envelope(id));
    _requireFound(await _setEnvelopeArchived(id, true), id);
    await (_db.update(_db.challenges)..where(
          (t) =>
              t.envelopeId.equals(id) &
              t.state.equals(ChallengeState.active.name),
        ))
        .write(
          ChallengesCompanion(state: Value(ChallengeState.dismissed.name)),
        );
  });

  /// Gives the active envelopes the order of [ids].
  Future<void> reorderEnvelopes(List<String> ids) => _transaction(() async {
    final known = {for (final e in (await load()).envelopes) e.id};
    if (ids.length != known.length || !known.containsAll(ids.toSet())) {
      throw ArgumentError('Not the active envelopes');
    }
    for (final (position, id) in ids.indexed) {
      await (_db.update(_db.envelopes)..where((t) => t.id.equals(id))).write(
        EnvelopesCompanion(position: Value(position)),
      );
    }
  });

  /// Creates or replaces an active reserve.
  Future<void> saveReserve(Reserve r) => _transaction(
    () => _db.into(_db.reserves).insertOnConflictUpdate(reserveRow(r)),
  );

  Future<void> archiveReserve(String id) => _transaction(() async {
    await _requireEmpty(Pocket.reserve(id));
    _requireFound(await _setReserveArchived(id, true), id);
  });

  /// Creates or replaces a project. At most [maxActiveProjects] are active.
  ///
  /// One that starts or resumes never takes the place of the main project.
  Future<void> saveProject(Project p) => _transaction(() async {
    if (p.isActive) {
      final s = await load();
      final main = s.mainProject ?? p;
      if (main.id != s.settings.mainProjectId) await setMainProject(main.id);
    }
    await _putProject(p);
  });

  Future<void> setMainProject(String id) =>
      _updateSettings(SettingsCompanion(mainProjectId: Value(id)));

  Future<void> _putProject(Project p) => _transaction(() async {
    if (p.isActive) {
      final others = (await load()).activeProjects.where((o) => o.id != p.id);
      if (others.length >= maxActiveProjects) {
        throw StateError('Too many active projects');
      }
    }
    await _db.into(_db.projects).insertOnConflictUpdate(projectRow(p));
    await (_db.delete(
      _db.milestones,
    )..where((t) => t.projectId.equals(p.id))).go();
    await (_db.delete(
      _db.suspensions,
    )..where((t) => t.projectId.equals(p.id))).go();
    await _db.batch((b) {
      b.insertAll(_db.milestones, milestoneRows(p));
      b.insertAll(_db.suspensions, suspensionRows(p));
    });
  });

  /// Adds photos and videos after the others. At most [maxProjectMedia].
  Future<void> addMedia(String projectId, List<(String, MediaKind)> added) =>
      _transaction(() async {
        final present = (await load()).mediaOf(projectId);
        if (present.length + added.length > maxProjectMedia) {
          throw StateError('Too many photos and videos');
        }
        final next = present.isEmpty ? 0 : present.last.position + 1;
        await _db.batch(
          (b) => b.insertAll(_db.projectMediaItems, [
            for (final (i, (id, kind)) in added.indexed)
              mediaRow(
                ProjectMedia(
                  id: id,
                  projectId: projectId,
                  kind: kind,
                  position: next + i,
                ),
              ),
          ]),
        );
      });

  /// Its file stays, so that [restoreMedia] can undo this.
  Future<void> removeMedia(String id) => _transaction(
    () =>
        (_db.delete(_db.projectMediaItems)..where((t) => t.id.equals(id))).go(),
  );

  Future<void> restoreMedia(ProjectMedia m) => _transaction(() async {
    if ((await load()).mediaOf(m.projectId).length >= maxProjectMedia) {
      throw StateError('Too many photos and videos');
    }
    await _db.into(_db.projectMediaItems).insertOnConflictUpdate(mediaRow(m));
  });

  /// Records the last [movements] of [p], saved with its new status.
  Future<void> closeProject(Project p, List<Movement> movements) =>
      _transaction(() async {
        await record(movements);
        await saveProject(p);
      });

  /// Keeps a purchase in mind until its reminder day.
  Future<void> postpone(PostponedPurchase p) => _transaction(
    () => _db
        .into(_db.postponedPurchases)
        .insertOnConflictUpdate(postponedRow(p)),
  );

  Future<void> dropPostponed(String id) => _transaction(
    () => (_db.delete(
      _db.postponedPurchases,
    )..where((t) => t.id.equals(id))).go(),
  );

  /// Records a purchase, and forgets that it was postponed.
  Future<void> recordPurchase(
    List<Movement> movements, {
    String? postponedId,
  }) => _transaction(() async {
    await record(movements);
    if (postponedId != null) await dropPostponed(postponedId);
  });

  /// Records the gap found on [on], if any, and that the budget was checked.
  Future<void> reconcileBudget(List<Movement> movements, Day on) =>
      _transaction(() async {
        await record(movements);
        await _updateSettings(SettingsCompanion(reconciledOn: Value('$on')));
      });

  Future<void> setStartDay(int startDay) async {
    if (startDay < 1 || startDay > 31) {
      throw ArgumentError.value(startDay, 'startDay', 'must be 1 to 31');
    }
    await _updateSettings(SettingsCompanion(startDay: Value(startDay)));
  }

  Future<void> setLocked(bool isLocked) =>
      _updateSettings(SettingsCompanion(isLocked: Value(isLocked)));

  Future<void> setHidesAmounts(bool hidesAmounts) =>
      _updateSettings(SettingsCompanion(hidesAmounts: Value(hidesAmounts)));

  /// A backup was saved on [on].
  Future<void> markExported(Day on) => _updateSettings(
    SettingsCompanion(
      exportedOn: Value('$on'),
      backupLaterOn: const Value(null),
    ),
  );

  Future<void> postponeBackup(Day on) =>
      _updateSettings(SettingsCompanion(backupLaterOn: Value('$on')));

  Future<void> recordUsage(UsageEvent e) =>
      _transaction(() => _db.into(_db.usageEvents).insert(usageRow(e)));

  Future<void> refuseAdvice(String key, Day on) => _transaction(
    () => _db
        .into(_db.adviceRefusals)
        .insertOnConflictUpdate(
          AdviceRefusalsCompanion.insert(key: key, refusedOn: '$on'),
        ),
  );

  Future<void> markAdviceShown(Advice advice, Day on) => _updateSettings(
    SettingsCompanion(
      shownOn: Value('$on'),
      shownRule: Value(advice.rule.name),
      shownTarget: Value(advice.targetId),
      shownAmount: Value(advice.amount),
    ),
  );

  /// Creates or updates a challenge. Only one can be active.
  Future<void> saveChallenge(Challenge c, ChallengeState state) =>
      _transaction(() async {
        if (state == ChallengeState.active) {
          final active = (await load()).activeChallenge;
          if (active != null &&
              (active.envelopeId != c.envelopeId || active.week != c.week)) {
            throw StateError('Another challenge is already active');
          }
        }
        await _db
            .into(_db.challenges)
            .insertOnConflictUpdate(challengeRow(c, state));
      });

  /// Ends an active challenge with the [movements] it leads to, only once.
  Future<void> settleChallenge(Challenge c, List<Movement> movements) =>
      _transaction(() async {
        final active = (await load()).activeChallenge;
        if (active?.envelopeId != c.envelopeId || active?.week != c.week) {
          throw StateError('This challenge is not active');
        }
        await record(movements);
        await saveChallenge(c, ChallengeState.settled);
      });

  /// Handles the money left in every period ended before [today]. Safe to
  /// call at each launch, even if the phone clock went back.
  Future<void> closeEndedPeriods(Day today) => _transaction(() async {
    final s = await load();
    final yesterday = today.addDays(-1);
    final closedThrough = s.settings.closedThrough;
    if (closedThrough != null && yesterday <= closedThrough) return;

    final created = [for (final e in s.envelopes) e.createdOn]..sort();
    if (created.isNotEmpty) {
      await record(
        closePeriods(
          envelopes: s.envelopes,
          projectOn: s.mainProjectOn,
          journal: s.journal,
          closedThrough: closedThrough ?? created.first.addDays(-1),
          today: today,
          startDay: s.settings.startDay,
        ),
      );
    }
    await _updateSettings(
      SettingsCompanion(closedThrough: Value('$yesterday')),
    );
  });

  /// Pays [r], then moves it to its next due date or archives it. Returns
  /// the id of the operation.
  Future<String> payReserve(
    Reserve r, {
    required int amount,
    required Day on,
    String? note,
    required NewId newId,
  }) => _transaction(() async {
    final payment = engine.payReserve(
      reserve: r,
      amount: amount,
      journal: (await load()).journal,
      on: on,
      note: note,
      newId: newId,
    );
    await record(payment.movements);
    final next = payment.next;
    await (next == null ? archiveReserve(r.id) : saveReserve(next));
    return payment.movements.first.operationId;
  });

  /// Replaces all the data, for example with an imported backup.
  Future<void> replaceAll(BudgetSnapshot s) => _transaction(() async {
    await _db.batch((b) {
      for (final table in <TableInfo<Table, Object?>>[
        _db.movements,
        _db.envelopes,
        _db.reserves,
        _db.milestones,
        _db.suspensions,
        _db.projectMediaItems,
        _db.projects,
        _db.challenges,
        _db.adviceRefusals,
        _db.settings,
        _db.postponedPurchases,
        _db.usageEvents,
      ]) {
        b.deleteAll(table);
      }
      b.insertAll(_db.movements, s.journal.movements.map(movementRow));
      b.insertAll(_db.envelopes, [
        for (final e in s.envelopes) envelopeRow(e),
        for (final e in s.archivedEnvelopes) envelopeRow(e, archived: true),
      ]);
      b.insertAll(_db.reserves, [
        for (final r in s.reserves) reserveRow(r),
        for (final r in s.archivedReserves) reserveRow(r, archived: true),
      ]);
      b.insertAll(_db.projects, s.projects.map(projectRow));
      b.insertAll(_db.milestones, s.projects.expand(milestoneRows));
      b.insertAll(_db.suspensions, s.projects.expand(suspensionRows));
      b.insertAll(_db.projectMediaItems, s.media.map(mediaRow));
      b.insertAll(_db.challenges, [
        for (final c in s.challenges) challengeRow(c.challenge, c.state),
      ]);
      b.insertAll(_db.adviceRefusals, [
        for (final MapEntry(:key, value: day) in s.refusedAdvice.entries)
          AdviceRefusalsCompanion.insert(key: key, refusedOn: '$day'),
      ]);
      b.insertAll(_db.postponedPurchases, s.postponed.map(postponedRow));
      b.insertAll(_db.usageEvents, s.usage.map(usageRow));
      b.insert(_db.settings, settingsRow(s.settings));
    });
  });

  /// Replaces the budget with an imported one, and closes the periods ended
  /// since. The lock and the hidden amounts stay those of this phone.
  Future<void> importBudget(BudgetSnapshot s, {required Day today}) =>
      _transaction(() async {
        final BudgetSettings current = (await load()).settings;
        await replaceAll(
          s.withSettings(
            s.settings.copyWith(
              isLocked: current.isLocked,
              hidesAmounts: current.hidesAmounts,
            ),
          ),
        );
        await closeEndedPeriods(today);
      });

  Future<void> deleteEverything() => replaceAll(BudgetSnapshot.empty);

  /// SQLite errors quote the values being written: they never leave here.
  Future<T> _transaction<T>(Future<T> Function() action) async {
    try {
      return await _db.transaction(action);
    } catch (e, trace) {
      final error = storageExceptionFrom(e);
      if (error == null) rethrow;
      Error.throwWithStackTrace(error, trace);
    }
  }

  Future<void> _updateSettings(SettingsCompanion changes) =>
      _transaction(() async {
        await _db
            .into(_db.settings)
            .insert(
              settingsRow(const BudgetSettings()),
              mode: InsertMode.insertOrIgnore,
            );
        await _db.update(_db.settings).write(changes);
      });

  Future<void> _requireEmpty(Pocket pocket) async {
    if ((await load()).journal.balance(pocket) != 0) {
      throw StateError('Only an empty pocket can be archived');
    }
  }

  void _requireFound(int changed, String id) {
    if (changed == 0) throw ArgumentError('Unknown id: $id');
  }

  Future<int> _setEnvelopeArchived(String id, bool archived) =>
      (_db.update(_db.envelopes)..where((t) => t.id.equals(id))).write(
        EnvelopesCompanion(archived: Value(archived)),
      );

  Future<int> _setReserveArchived(String id, bool archived) =>
      (_db.update(_db.reserves)..where((t) => t.id.equals(id))).write(
        ReservesCompanion(archived: Value(archived)),
      );

  /// An archived pocket that holds money again would hide it from the user.
  Future<void> _reopenNonEmpty() async {
    final s = await load();
    for (final e in s.archivedEnvelopes) {
      if (s.journal.balance(e.pocket) != 0) {
        await _setEnvelopeArchived(e.id, false);
      }
    }
    for (final r in s.archivedReserves) {
      if (s.journal.balance(r.pocket) != 0) {
        await _setReserveArchived(r.id, false);
      }
    }
  }
}
