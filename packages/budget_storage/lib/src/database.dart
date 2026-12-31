import 'package:drift/drift.dart';

import 'database.steps.dart';

part 'database.g.dart';

/// Days are ISO texts and enums are stored by name. Balances are never
/// stored: they are derived from the movements.
@DataClassName('MovementRow')
@TableIndex(name: 'movements_operation', columns: {#operationId})
class Movements extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get id => text().unique()();
  TextColumn get kind => text()();
  TextColumn get date => text()();
  IntColumn get amount => integer()();
  TextColumn get fromKind => text().nullable()();
  TextColumn get fromId => text().nullable()();
  TextColumn get toKind => text().nullable()();
  TextColumn get toId => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get fundsFrom => text().nullable()();
  BoolColumn get isRepayment => boolean()();
  TextColumn get operationId => text()();
}

@DataClassName('EnvelopeRow')
class Envelopes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get position => integer()();
  TextColumn get createdOn => text()();
  BoolColumn get essential => boolean()();
  TextColumn get period => text()();
  TextColumn get type => text()();
  TextColumn get leftover => text()();
  TextColumn get fundingKind => text()();
  IntColumn get fundingValue => integer().nullable()();
  BoolColumn get archived => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ReserveRow')
class Reserves extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get target => integer()();
  TextColumn get due => text()();
  IntColumn get dueDay => integer()();
  TextColumn get repeat => text()();
  BoolColumn get archived => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ProjectRow')
class Projects extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get target => integer()();
  IntColumn get plannedMonthly => integer()();
  TextColumn get createdOn => text()();
  TextColumn get resumedOn => text().nullable()();
  TextColumn get status => text()();
  TextColumn get fundingKind => text()();
  IntColumn get fundingValue => integer().nullable()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get deadline => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SuspensionRow')
class Suspensions extends Table {
  TextColumn get projectId =>
      text().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get start => text()();
  TextColumn get until => text()();

  @override
  Set<Column> get primaryKey => {projectId, start};
}

/// A photo or a video of a project. Its file is named after [id].
@DataClassName('MediaRow')
class ProjectMediaItems extends Table {
  TextColumn get id => text()();
  TextColumn get projectId =>
      text().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MilestoneRow')
class Milestones extends Table {
  TextColumn get projectId =>
      text().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get name => text()();
  IntColumn get amount => integer()();

  @override
  Set<Column> get primaryKey => {projectId, position};
}

@DataClassName('ChallengeRow')
class Challenges extends Table {
  TextColumn get envelopeId => text()();
  TextColumn get weekStart => text()();
  TextColumn get weekEnd => text()();
  IntColumn get reference => integer()();
  IntColumn get target => integer()();
  TextColumn get state => text()();

  @override
  Set<Column> get primaryKey => {envelopeId, weekStart};
}

@DataClassName('AdviceRefusalRow')
class AdviceRefusals extends Table {
  TextColumn get key => text()();
  TextColumn get refusedOn => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// A single row, with id 1.
@DataClassName('SettingsRow')
class Settings extends Table {
  IntColumn get id => integer()();
  IntColumn get startDay => integer()();
  TextColumn get closedThrough => text().nullable()();
  TextColumn get shownOn => text().nullable()();
  TextColumn get shownRule => text().nullable()();
  TextColumn get shownTarget => text().nullable()();
  IntColumn get shownAmount => integer().nullable()();
  TextColumn get reconciledOn => text().nullable()();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();
  BoolColumn get hidesAmounts => boolean().withDefault(const Constant(false))();
  TextColumn get exportedOn => text().nullable()();
  TextColumn get backupLaterOn => text().nullable()();
  TextColumn get mainProjectId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PostponedRow')
class PostponedPurchases extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().nullable()();
  IntColumn get price => integer()();
  TextColumn get envelopeId => text()();
  TextColumn get remindOn => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('UsageRow')
class UsageEvents extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get kind => text()();
  TextColumn get day => text()();
  IntColumn get millis => integer().nullable()();
}

@DriftDatabase(
  tables: [
    Movements,
    Envelopes,
    Reserves,
    Projects,
    Milestones,
    Challenges,
    AdviceRefusals,
    Settings,
    PostponedPurchases,
    UsageEvents,
    Suspensions,
    ProjectMediaItems,
  ],
)
class BudgetDatabase extends _$BudgetDatabase {
  BudgetDatabase(super.e);

  @override
  int get schemaVersion => 6;

  /// All or nothing: an interrupted migration leaves the old file readable.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) => transaction(() => _upgrade(m, from, to)),
  );

  static final _upgrade = stepByStep(
    from1To2: (m, schema) async {
      final reserves = schema.reserves;
      await m.alterTable(
        TableMigration(
          reserves,
          newColumns: [reserves.dueDay],
          columnTransformer: {
            // Days are stored as 2027-06-15.
            reserves.dueDay: const CustomExpression<int>(
              'CAST(substr(due, 9, 2) AS INTEGER)',
            ),
          },
        ),
      );
      await m.addColumn(schema.projects, schema.projects.resumedOn);
      await m.createTable(schema.postponedPurchases);
      await m.addColumn(schema.settings, schema.settings.reconciledOn);
    },
    from2To3: (m, schema) async {
      final settings = schema.settings;
      await m.createTable(schema.usageEvents);
      await m.addColumn(settings, settings.isLocked);
      await m.addColumn(settings, settings.hidesAmounts);
      await m.addColumn(settings, settings.exportedOn);
      await m.addColumn(settings, settings.backupLaterOn);
    },
    from3To4: (m, schema) =>
        m.addColumn(schema.settings, schema.settings.mainProjectId),
    from4To5: (m, schema) async {
      await m.createTable(schema.suspensions);
      await m.createTable(schema.projectMediaItems);
      await m.addColumn(schema.projects, schema.projects.description);
    },
    from5To6: (m, schema) async {
      await m.addColumn(schema.projects, schema.projects.deadline);
    },
  );
}
