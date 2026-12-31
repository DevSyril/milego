import 'dart:io';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:test/test.dart';

final testKey = 'ab' * 32;

/// A repository on a new encrypted file, removed after the test.
Future<BudgetRepository> newRepository() async {
  // Each repository has its own file, so several at once are safe.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final dir = Directory.systemTemp.createTempSync('budget_storage');
  final db = await openBudgetDatabase(File('${dir.path}/b.db'), key: testKey);
  addTearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });
  return BudgetRepository(db);
}

int _n = 0;
String newId() => 'm${_n++}';

Movement opening(int amount, Day on) => Movement(
  id: newId(),
  kind: MovementKind.opening,
  date: on,
  amount: amount,
  to: Pocket.unallocated,
);

Movement transfer(int amount, Day on, Pocket to) => Movement(
  id: newId(),
  kind: MovementKind.transfer,
  date: on,
  amount: amount,
  from: Pocket.unallocated,
  to: to,
);

/// Uses every field of every type at least once. With an older
/// [schema], only what it could hold: `v1.db`,
/// `v2.db`, `v3.db` and `v4.db` were made from it.
BudgetSnapshot fullSnapshot({int schema = 6}) {
  final v1 = schema == 1;
  final v3 = schema >= 3;
  final v5 = schema >= 5;
  final v6 = schema >= 6;
  const fun = Pocket.envelope('fun');
  const moto = Pocket.project('moto');
  final april = Day(2027, 4, 1);
  return BudgetSnapshot(
    journal: Journal([
      Movement(
        id: 'z',
        kind: MovementKind.opening,
        date: april,
        amount: 100000,
        to: Pocket.unallocated,
      ),
      Movement(
        id: 'a',
        kind: MovementKind.income,
        date: Day(2027, 4, 28),
        amount: 50000,
        to: Pocket.unallocated,
        note: "Salaire d'avril 🎒 d'Ayélé",
      ),
      Movement(
        id: 'b',
        kind: MovementKind.allocation,
        date: Day(2027, 4, 28),
        fundsFrom: Day(2027, 5, 1),
        amount: 20000,
        from: Pocket.unallocated,
        to: fun,
        operationId: 'a',
      ),
      Movement(
        id: 'c',
        kind: MovementKind.transfer,
        date: april,
        amount: 9000,
        from: Pocket.unallocated,
        to: moto,
      ),
      Movement(
        id: 'd',
        kind: MovementKind.expense,
        date: april,
        amount: 1000,
        from: moto,
      ),
      Movement(
        id: 'e',
        kind: MovementKind.transfer,
        date: Day(2027, 4, 2),
        amount: 1000,
        from: Pocket.unallocated,
        to: moto,
        isRepayment: true,
      ),
      Movement(
        id: 'f',
        kind: MovementKind.adjustment,
        date: Day(2027, 4, 3),
        amount: 500,
        from: Pocket.unallocated,
      ),
      Movement(
        id: 'g',
        kind: MovementKind.transfer,
        date: Day(2027, 4, 3),
        amount: 15000,
        from: Pocket.unallocated,
        to: const Pocket.reserve('rent'),
      ),
      Movement(
        id: 'close:fun:2027-04-30',
        kind: MovementKind.closing,
        date: Day(2027, 4, 30),
        amount: 10,
        from: fun,
        to: moto,
      ),
    ]),
    envelopes: [
      Envelope(
        id: 'food',
        name: 'Alimentation',
        position: 0,
        createdOn: Day(2027, 1, 1),
        essential: true,
        funding: PercentFunding(50),
      ),
      Envelope(
        id: 'fun',
        name: "Loisirs d'été",
        position: 1,
        createdOn: Day(2027, 1, 2),
        period: EnvelopePeriod.week,
        leftover: Leftover.toProject,
        funding: FixedFunding(10000),
      ),
      Envelope(
        id: 'home',
        name: 'Loyer',
        position: 2,
        createdOn: Day(2027, 1, 3),
        type: EnvelopeType.singlePayment,
        leftover: Leftover.toUnallocated,
      ),
    ],
    archivedEnvelopes: [
      Envelope(
        id: 'old',
        name: 'Ancienne',
        position: 9,
        createdOn: Day(2026, 1, 1),
      ),
    ],
    reserves: [
      Reserve(
        id: 'rent',
        name: 'Assurance',
        target: 45000,
        due: Day(2027, 6, 15),
        repeat: Repeat.quarterly,
      ),
      Reserve(
        id: 'tax',
        name: 'Taxe',
        target: 90000,
        due: v1 ? Day(2027, 9, 1) : Day(2027, 9, 30),
        dueDay: v1 ? null : 31,
        repeat: Repeat.yearly,
      ),
    ],
    archivedReserves: [
      Reserve(id: 'gone', name: 'Fête', target: 10, due: Day(2027, 1, 5)),
    ],
    projects: [
      Project(
        id: 'trip',
        name: 'Voyage',
        target: 1000,
        plannedMonthly: 0,
        createdOn: Day(2026, 1, 1),
        status: ProjectStatus.completed,
      ),
      Project(
        id: 'moto',
        name: 'Moto',
        target: 500000,
        plannedMonthly: 30000,
        createdOn: Day(2027, 1, 1),
        resumedOn: v1 ? null : Day(2027, 3, 5),
        funding: PercentFunding(20),
        milestones: [
          for (var i = 5; i >= 1; i--) Milestone('Palier $i', i * 1000),
        ],
        deadline: v6 ? Day(2028, 8, 15) : null,
        description: v5 ? "Une Honda d'occasion 🏍️\nrévisée par Édem" : '',
        suspensions: [
          if (v5) ...[
            Suspension(Day(2028, 1, 1), Day(2028, 2, 1)),
            Suspension(Day(2027, 2, 1), Day(2027, 2, 10)),
          ],
        ],
      ),
    ],
    challenges: [
      StoredChallenge(
        Challenge(
          envelopeId: 'fun',
          week: Period(Day(2027, 3, 29), Day(2027, 4, 4)),
          reference: 9000,
          target: 7200,
        ),
        ChallengeState.settled,
      ),
      StoredChallenge(
        Challenge(
          envelopeId: 'fun',
          week: Period(Day(2027, 4, 5), Day(2027, 4, 11)),
          reference: 10000,
          target: 8000,
        ),
        ChallengeState.active,
      ),
    ],
    media: [
      if (v5) ...[
        ProjectMedia(
          id: 'z-photo',
          projectId: 'moto',
          kind: MediaKind.photo,
          position: 0,
        ),
        ProjectMedia(
          id: 'film',
          projectId: 'moto',
          kind: MediaKind.video,
          position: 1,
        ),
        ProjectMedia(
          id: 'a-photo',
          projectId: 'moto',
          kind: MediaKind.photo,
          position: 3,
        ),
        ProjectMedia(
          id: 'beach',
          projectId: 'trip',
          kind: MediaKind.photo,
          position: 0,
        ),
      ],
    ],
    refusedAdvice: {'fastEnvelope:fun': Day(2027, 4, 2)},
    settings: BudgetSettings(
      startDay: 25,
      closedThrough: Day(2027, 4, 30),
      shownOn: Day(2027, 5, 1),
      shown: const Advice(AdviceRule.lateReserve, 'rent', 15000),
      reconciledOn: v1 ? null : Day(2027, 4, 3),
      isLocked: v3,
      hidesAmounts: v3,
      exportedOn: v3 ? Day(2027, 4, 4) : null,
      backupLaterOn: v3 ? Day(2027, 4, 5) : null,
      mainProjectId: schema >= 4 ? 'moto' : null,
    ),
    usage: [
      if (v3) ...[
        UsageEvent(UsageKind.entry, Day(2027, 4, 6), millis: 5200),
        UsageEvent(UsageKind.afford, Day(2027, 4, 5)),
      ],
    ],
    postponed: [
      if (!v1) ...[
        PostponedPurchase(
          id: 'p2',
          name: "Casque d'Ayélé",
          price: 12000,
          envelopeId: 'fun',
          remindOn: Day(2027, 4, 12),
        ),
        PostponedPurchase(
          id: 'p1',
          price: 500,
          envelopeId: 'old',
          remindOn: Day(2027, 4, 13),
        ),
      ],
    ],
  );
}

/// Every stored value, written by hand so that a field forgotten by the
/// library cannot be forgotten here too.
List<Object?> describe(BudgetSnapshot s) => [
  for (final m in s.journal.movements) describeMovement(m),
  for (final (archived, list) in [
    (false, s.envelopes),
    (true, s.archivedEnvelopes),
  ])
    for (final e in list)
      '$archived ${e.id}|${e.name}|${e.position}|${e.createdOn}|${e.essential}|'
          '${e.period}|${e.type}|${e.leftover}|${describeFunding(e.funding)}',
  for (final (archived, list) in [
    (false, s.reserves),
    (true, s.archivedReserves),
  ])
    for (final r in list)
      '$archived ${r.id}|${r.name}|${r.target}|${r.due}|${r.dueDay}|${r.repeat}',
  for (final p in s.projects)
    '${p.id}|${p.name}|${p.target}|${p.plannedMonthly}|${p.createdOn}|'
        '${p.resumedOn}|${p.status}|${describeFunding(p.funding)}|'
        '${[for (final m in p.milestones) '${m.name}=${m.amount}']}|'
        '${p.description}|${p.deadline}|'
        '${[for (final s in p.suspensions) '${s.start}>${s.until}']}',
  for (final m in s.media) '${m.id}|${m.projectId}|${m.kind}|${m.position}',
  for (final c in s.challenges)
    '${c.challenge.envelopeId}|${c.challenge.week}|${c.challenge.reference}|'
        '${c.challenge.target}|${c.state}',
  '${s.refusedAdvice}',
  '${s.settings.startDay}|${s.settings.closedThrough}|${s.settings.shownOn}|'
      '${s.settings.shown?.key}|${s.settings.shown?.amount}|'
      '${s.settings.reconciledOn}|${s.settings.isLocked}|'
      '${s.settings.hidesAmounts}|${s.settings.exportedOn}|'
      '${s.settings.backupLaterOn}|${s.settings.mainProjectId}',
  for (final u in s.usage) '${u.kind}|${u.on}|${u.millis}',
  for (final p in s.postponed)
    '${p.id}|${p.name}|${p.price}|${p.envelopeId}|${p.remindOn}',
];

String describeMovement(Movement m) =>
    '${m.id}|${m.kind}|${m.date}|${m.amount}|${m.from}|${m.to}|${m.note}|'
    '${m.fundsFrom}|${m.isRepayment}|${m.operationId}';

String describeFunding(Funding f) => switch (f) {
  NoFunding() => 'none',
  FixedFunding(:final amount) => 'fixed $amount',
  PercentFunding(:final percent) => '$percent %',
};
