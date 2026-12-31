import 'package:budget_engine/budget_engine.dart';
import 'package:drift/drift.dart';

import 'database.dart';
import 'snapshot.dart';

T enumFrom<T extends Enum>(List<T> values, String name, String column) =>
    values.asNameMap()[name] ??
    (throw StateError('Unknown value in column $column'));

Day? _dayOrNull(String? text) => text == null ? null : Day.parse(text);

Pocket? pocketFrom(String? kind, String? id) {
  if (kind == null) return null;
  return switch (enumFrom(PocketKind.values, kind, 'pocket kind')) {
    PocketKind.unallocated => Pocket.unallocated,
    PocketKind.envelope => Pocket.envelope(id!),
    PocketKind.reserve => Pocket.reserve(id!),
    PocketKind.project => Pocket.project(id!),
  };
}

Movement movementFrom(MovementRow r) => Movement(
  id: r.id,
  kind: enumFrom(MovementKind.values, r.kind, 'movements.kind'),
  date: Day.parse(r.date),
  amount: r.amount,
  from: pocketFrom(r.fromKind, r.fromId),
  to: pocketFrom(r.toKind, r.toId),
  note: r.note,
  fundsFrom: _dayOrNull(r.fundsFrom),
  isRepayment: r.isRepayment,
  operationId: r.operationId,
);

/// Without `seq`: a new row goes last, an updated one keeps its place.
MovementsCompanion movementRow(Movement m) => MovementsCompanion.insert(
  id: m.id,
  kind: m.kind.name,
  date: '${m.date}',
  amount: m.amount,
  fromKind: Value(m.from?.kind.name),
  fromId: Value(m.from?.id),
  toKind: Value(m.to?.kind.name),
  toId: Value(m.to?.id),
  note: Value(m.note),
  fundsFrom: Value(m.fundsFrom?.toString()),
  isRepayment: m.isRepayment,
  operationId: m.operationId,
);

const _noFunding = 'none';
const _fixedFunding = 'fixed';
const _percentFunding = 'percent';

Funding fundingFrom(String kind, int? value) => switch (kind) {
  _noFunding => const NoFunding(),
  _fixedFunding => FixedFunding(value!),
  _percentFunding => PercentFunding(value!),
  _ => throw StateError('Unknown value in column funding_kind'),
};

(String, int?) fundingColumns(Funding f) => switch (f) {
  NoFunding() => (_noFunding, null),
  FixedFunding(:final amount) => (_fixedFunding, amount),
  PercentFunding(:final percent) => (_percentFunding, percent),
};

Envelope envelopeFrom(EnvelopeRow r) => Envelope(
  id: r.id,
  name: r.name,
  position: r.position,
  createdOn: Day.parse(r.createdOn),
  essential: r.essential,
  period: enumFrom(EnvelopePeriod.values, r.period, 'envelopes.period'),
  type: enumFrom(EnvelopeType.values, r.type, 'envelopes.type'),
  leftover: enumFrom(Leftover.values, r.leftover, 'envelopes.leftover'),
  funding: fundingFrom(r.fundingKind, r.fundingValue),
);

Reserve reserveFrom(ReserveRow r) => Reserve(
  id: r.id,
  name: r.name,
  target: r.target,
  due: Day.parse(r.due),
  dueDay: r.dueDay,
  repeat: enumFrom(Repeat.values, r.repeat, 'reserves.repeat'),
);

Project projectFrom(
  ProjectRow r,
  List<MilestoneRow> milestones,
  List<SuspensionRow> suspensions,
) => Project(
  id: r.id,
  name: r.name,
  target: r.target,
  plannedMonthly: r.plannedMonthly,
  createdOn: Day.parse(r.createdOn),
  resumedOn: _dayOrNull(r.resumedOn),
  deadline: _dayOrNull(r.deadline),
  status: enumFrom(ProjectStatus.values, r.status, 'projects.status'),
  funding: fundingFrom(r.fundingKind, r.fundingValue),
  milestones: [for (final m in milestones) Milestone(m.name, m.amount)],
  description: r.description,
  suspensions: [
    for (final s in suspensions)
      Suspension(Day.parse(s.start), Day.parse(s.until)),
  ],
);

ProjectMedia mediaFrom(MediaRow r) => ProjectMedia(
  id: r.id,
  projectId: r.projectId,
  kind: enumFrom(MediaKind.values, r.kind, 'project_media_items.kind'),
  position: r.position,
);

StoredChallenge challengeFrom(ChallengeRow r) => StoredChallenge(
  Challenge(
    envelopeId: r.envelopeId,
    week: Period(Day.parse(r.weekStart), Day.parse(r.weekEnd)),
    reference: r.reference,
    target: r.target,
  ),
  enumFrom(ChallengeState.values, r.state, 'challenges.state'),
);

BudgetSettings settingsFrom(SettingsRow? r) {
  if (r == null) return const BudgetSettings();
  final rule = r.shownRule;
  return BudgetSettings(
    startDay: r.startDay,
    closedThrough: _dayOrNull(r.closedThrough),
    shownOn: _dayOrNull(r.shownOn),
    shown: rule == null
        ? null
        : Advice(
            enumFrom(AdviceRule.values, rule, 'settings.shown_rule'),
            r.shownTarget!,
            r.shownAmount!,
          ),
    reconciledOn: _dayOrNull(r.reconciledOn),
    isLocked: r.isLocked,
    hidesAmounts: r.hidesAmounts,
    exportedOn: _dayOrNull(r.exportedOn),
    backupLaterOn: _dayOrNull(r.backupLaterOn),
    mainProjectId: r.mainProjectId,
  );
}

EnvelopesCompanion envelopeRow(Envelope e, {bool archived = false}) {
  final (kind, value) = fundingColumns(e.funding);
  return EnvelopesCompanion.insert(
    id: e.id,
    name: e.name,
    position: e.position,
    createdOn: '${e.createdOn}',
    essential: e.essential,
    period: e.period.name,
    type: e.type.name,
    leftover: e.leftover.name,
    fundingKind: kind,
    fundingValue: Value(value),
    archived: archived,
  );
}

ReservesCompanion reserveRow(Reserve r, {bool archived = false}) =>
    ReservesCompanion.insert(
      id: r.id,
      name: r.name,
      target: r.target,
      due: '${r.due}',
      dueDay: r.dueDay,
      repeat: r.repeat.name,
      archived: archived,
    );

ProjectsCompanion projectRow(Project p) {
  final (kind, value) = fundingColumns(p.funding);
  return ProjectsCompanion.insert(
    id: p.id,
    name: p.name,
    target: p.target,
    plannedMonthly: p.plannedMonthly,
    createdOn: '${p.createdOn}',
    resumedOn: Value(p.resumedOn?.toString()),
    deadline: Value(p.deadline?.toString()),
    status: p.status.name,
    fundingKind: kind,
    fundingValue: Value(value),
    description: Value(p.description),
  );
}

List<SuspensionsCompanion> suspensionRows(Project p) => [
  for (final s in p.suspensions)
    SuspensionsCompanion.insert(
      projectId: p.id,
      start: '${s.start}',
      until: '${s.until}',
    ),
];

ProjectMediaItemsCompanion mediaRow(ProjectMedia m) =>
    ProjectMediaItemsCompanion.insert(
      id: m.id,
      projectId: m.projectId,
      kind: m.kind.name,
      position: m.position,
    );

List<MilestonesCompanion> milestoneRows(Project p) => [
  for (final (i, m) in p.milestones.indexed)
    MilestonesCompanion.insert(
      projectId: p.id,
      position: i,
      name: m.name,
      amount: m.amount,
    ),
];

ChallengesCompanion challengeRow(Challenge c, ChallengeState state) =>
    ChallengesCompanion.insert(
      envelopeId: c.envelopeId,
      weekStart: '${c.week.start}',
      weekEnd: '${c.week.end}',
      reference: c.reference,
      target: c.target,
      state: state.name,
    );

SettingsCompanion settingsRow(BudgetSettings s) => SettingsCompanion.insert(
  id: const Value(1),
  startDay: s.startDay,
  closedThrough: Value(s.closedThrough?.toString()),
  shownOn: Value(s.shownOn?.toString()),
  shownRule: Value(s.shown?.rule.name),
  shownTarget: Value(s.shown?.targetId),
  shownAmount: Value(s.shown?.amount),
  reconciledOn: Value(s.reconciledOn?.toString()),
  isLocked: Value(s.isLocked),
  hidesAmounts: Value(s.hidesAmounts),
  exportedOn: Value(s.exportedOn?.toString()),
  backupLaterOn: Value(s.backupLaterOn?.toString()),
  mainProjectId: Value(s.mainProjectId),
);

PostponedPurchase postponedFrom(PostponedRow r) => PostponedPurchase(
  id: r.id,
  name: r.name,
  price: r.price,
  envelopeId: r.envelopeId,
  remindOn: Day.parse(r.remindOn),
);

PostponedPurchasesCompanion postponedRow(PostponedPurchase p) =>
    PostponedPurchasesCompanion.insert(
      id: p.id,
      name: Value(p.name),
      price: p.price,
      envelopeId: p.envelopeId,
      remindOn: '${p.remindOn}',
    );

UsageEvent usageFrom(UsageRow r) => UsageEvent(
  enumFrom(UsageKind.values, r.kind, 'usage_events.kind'),
  Day.parse(r.day),
  millis: r.millis,
);

UsageEventsCompanion usageRow(UsageEvent u) => UsageEventsCompanion.insert(
  kind: u.kind.name,
  day: '${u.on}',
  millis: Value(u.millis),
);
