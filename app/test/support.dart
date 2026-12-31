import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Tristate;

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/app.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/core/today.dart';
import 'package:milego/data/backup_files.dart';
import 'package:milego/data/key_store.dart';
import 'package:milego/data/media_files.dart';
import 'package:milego/data/providers.dart';
import 'package:milego/lock/authenticator.dart';
import 'package:milego/reminders/reminder_keeper.dart';
import 'package:milego/reminders/reminder_plan.dart';
import 'package:milego/reminders/reminder_scheduler.dart';

final testDay = Day(2027, 4, 10);

final class MemoryKeyStore implements DatabaseKeyStore {
  MemoryKeyStore([String? key]) {
    if (key != null) slots[defaultKeySlot] = key;
  }
  final slots = <String, String>{};
  String? get key => slots[defaultKeySlot];
  bool failsToWrite = false;
  bool failsToRead = false;

  @override
  Future<String?> read({String slot = defaultKeySlot}) async {
    if (failsToRead) throw StateError('vault');
    return slots[slot];
  }

  @override
  Future<void> write(String key, {String slot = defaultKeySlot}) async {
    if (failsToWrite) throw StateError('vault');
    slots[slot] = key;
  }
}

final class MemoryScheduler implements ReminderScheduler {
  final calls = <List<Reminder>>[];
  int asked = 0;
  bool fails = false;

  @override
  Future<void> askPermission() async {
    asked++;
    if (fails) throw StateError('notifications');
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    if (fails) throw StateError('notifications');
    calls.add(reminders);
  }
}

/// The phone's own lock. Asked again and again, it always gives [answer].
final class MemoryAuthenticator implements Authenticator {
  bool hasLock = true;
  AuthResult answer = AuthResult.success;
  int asked = 0;

  /// What happens while the phone asks.
  Future<void> Function()? meanwhile;

  @override
  Future<bool> hasPhoneLock() async => hasLock;

  @override
  Future<AuthResult> authenticate() async {
    asked++;
    await meanwhile?.call();
    return hasLock ? answer : AuthResult.noPhoneLock;
  }
}

/// Keeps the files in memory. A null [picked] or a false [saves] means that
/// the user gave up.
final class MemoryBackupFiles implements BackupFiles {
  final saved = <String, Uint8List>{};
  bool saves = true;
  Uint8List? picked;
  Object? error;

  @override
  Future<bool> save(String name, Uint8List bytes) async {
    if (error case final e?) throw e;
    if (saves) saved[name] = bytes;
    return saves;
  }

  @override
  Future<Uint8List?> pick() async {
    if (error case final e?) throw e;
    return picked;
  }
}

/// The real one takes seconds in an isolate, out of reach of widget tests.
final class PlainBackupCodec implements BackupCodec {
  Future<void>? delay;
  int encoded = 0;

  /// Given instead of the real one.
  Uint8List? result;

  @override
  Future<Uint8List> encode(BackupContent content, String password) async {
    encoded++;
    await delay;
    if (result case final result?) return result;
    return utf8.encode(
      jsonEncode({'password': password, 'budget': contentToJson(content)}),
    );
  }

  @override
  Future<BackupContent> decode(Uint8List bytes, String password) async {
    final Map<String, Object?> json;
    try {
      json = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
    } on FormatException {
      throw const BackupException(BackupError.notABackup);
    }
    if (json['version'] == 2) {
      throw const BackupException(BackupError.unsupportedVersion);
    }
    if (json['password'] != password) {
      throw const BackupException(BackupError.wrongPasswordOrDamaged);
    }
    return contentFromJson(json['budget'] as Map<String, Object?>);
  }
}

/// One white pixel, that Flutter can really decode.
final testPhoto = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/'
  'PchI7wAAAABJRU5ErkJggg==',
);

final class MemoryMediaFiles implements MediaFiles {
  final files = <String, Uint8List>{};
  Object? error;

  @override
  Future<void> keep(String id, File picked) => write(id, testPhoto);

  @override
  Future<void> write(String id, Uint8List bytes) async {
    if (error case final e?) throw e;
    files[id] = bytes;
  }

  @override
  Future<Uint8List?> read(String id) async => files[id];

  @override
  File file(String id) => File('/nonexistent/$id');

  @override
  ImageProvider image(String id) =>
      MemoryImage(files[id] ?? Uint8List.fromList([0]));

  @override
  Future<void> sweep(Set<String> kept) async =>
      files.removeWhere((id, _) => !kept.contains(id));
}

/// The phone's gallery. An empty [picked] means that the user gave up.
final class MemoryMediaPicker implements MediaPicker {
  List<PickedMedia> picked = const [];

  /// How many times the copies were deleted.
  int cleanings = 0;
  final limits = <int>[];

  @override
  Future<List<PickedMedia>> pick({required int limit}) async {
    limits.add(limit);
    return picked;
  }

  @override
  Future<void> clean() async => cleanings++;
}

/// The app on a small phone, with a real repository in memory.
final class TestApp {
  TestApp._(this.tester, this.repository, this._db, this._today);

  final WidgetTester tester;
  final BudgetRepository repository;
  final reminders = MemoryScheduler();
  final files = MemoryBackupFiles();
  final codec = PlainBackupCodec();
  final authenticator = MemoryAuthenticator();
  final media = MemoryMediaFiles();
  final gallery = MemoryMediaPicker();
  Duration _time = const Duration(hours: 12);
  final BudgetDatabase _db;
  Day _today;

  Future<BudgetSnapshot> load() => repository.load();

  /// As if the phone was full: reading still works.
  Future<void> failWrites({String? only}) async {
    for (final table in _db.allTables) {
      if (only != null && table.actualTableName != only) continue;
      for (final write in ['INSERT', 'UPDATE', 'DELETE']) {
        final name = table.actualTableName;
        await _db.customStatement(
          'CREATE TEMP TRIGGER fail_${name}_$write BEFORE $write ON "$name" '
          "BEGIN SELECT RAISE(ABORT, 'full'); END",
        );
      }
    }
  }

  /// As if the phone was used again on [day].
  Future<void> goTo(Day day) async {
    _today = day;
    leave();
    comeBack();
    await tester.pumpAndSettle();
  }

  /// As if another app was used for [time].
  Future<void> goAway(Duration time) async {
    leave();
    await tester.pump();
    pass(time);
    comeBack();
    await tester.pumpAndSettle();
  }

  void pass(Duration time) => _time += time;

  void leave() {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
  }

  void comeBack() {
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fill(String label, String text) async {
    final field = find.widgetWithText(TextField, label);
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    await tester.pumpAndSettle();
  }

  /// From the welcome to the first question.
  Future<void> begin() => tapText('Créer mon budget');

  /// From any tab.
  Future<void> openHistory() async {
    await tap(find.byIcon(MilegoIcons.chartNoAxesColumn));
    await tapText('Tous les mouvements');
  }

  /// The date the picker proposes: in six months.
  Future<void> pickDeadline() async {
    await tapText('Choisir une échéance');
    await tapText('OK');
  }

  Future<void> back() => tap(find.byType(BackButton));

  Future<void> tapText(String text) => tap(find.text(text));

  Future<void> type(String digits) async {
    for (final d in digits.split('')) {
      await tester.tap(find.widgetWithText(InkWell, d).last);
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }
}

Future<TestApp> pumpApp(
  WidgetTester tester, {
  BudgetSnapshot? snapshot,
  Day? today,
  double textScale = 1,
  Size size = const Size(360, 640),
  Brightness brightness = Brightness.light,
  void Function(MemoryAuthenticator phone)? phone,
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final db = BudgetDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  final repository = BudgetRepository(db);
  if (snapshot != null) await repository.replaceAll(snapshot);

  final app = TestApp._(tester, repository, db, today ?? testDay);
  phone?.call(app.authenticator);
  var ids = 0;
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        clockProvider.overrideWithValue(
          () => DateTime(
            app._today.year,
            app._today.month,
            app._today.day,
          ).add(app._time),
        ),
        repositoryProvider.overrideWithValue(repository),
        reminderSchedulerProvider.overrideWithValue(app.reminders),
        databaseFileProvider.overrideWith(
          (_) => File('/nonexistent/budget.db'),
        ),
        authenticatorProvider.overrideWithValue(app.authenticator),
        backupFilesProvider.overrideWithValue(app.files),
        backupCodecProvider.overrideWithValue(app.codec),
        mediaFilesProvider.overrideWithValue(app.media),
        mediaPickerProvider.overrideWithValue(app.gallery),
        newIdProvider.overrideWithValue(() => 'new${ids++}'),
      ],
      child: const MilegoApp(home: ReminderKeeper(child: BudgetGate())),
    ),
  );
  await tester.pumpAndSettle();
  return app;
}

/// Money moved without going through a screen.
Movement movement(
  MovementKind kind,
  int amount, {
  Pocket? from,
  Pocket? to,
  Day? on,
  String? id,
  String? operationId,
  String? note,
}) => Movement(
  id: id ?? 'm${_movementIds++}',
  kind: kind,
  date: on ?? Day(2027, 4, 1),
  amount: amount,
  from: from,
  to: to,
  note: note,
  operationId: operationId,
);
var _movementIds = 0;

Envelope envelope(
  String id, {
  String? name,
  int position = 0,
  bool essential = false,
  EnvelopeType type = EnvelopeType.daily,
  EnvelopePeriod period = EnvelopePeriod.month,
  Leftover leftover = Leftover.carryOver,
  Funding? funding,
  Day? createdOn,
}) => Envelope(
  id: id,
  name: name ?? id,
  position: position,
  createdOn: createdOn ?? Day(2027, 1, 1),
  essential: essential,
  type: type,
  period: period,
  leftover: leftover,
  funding: funding,
);

Project project({int target = 500000, int monthly = 30000, Day? createdOn}) =>
    Project(
      id: 'moto',
      name: 'Moto',
      target: target,
      plannedMonthly: monthly,
      createdOn: createdOn ?? Day(2027, 3, 10),
      funding: monthly > 0 ? FixedFunding(monthly) : null,
    );

/// Opens the budget with [unallocated] and gives each envelope its money.
Journal journalWith({
  int unallocated = 0,
  Map<Pocket, int> held = const {},
  List<Movement> then = const [],
}) {
  final total = held.values.fold(unallocated, (sum, a) => sum + a);
  return Journal([
    if (total > 0)
      movement(MovementKind.opening, total, to: Pocket.unallocated),
    for (final MapEntry(key: pocket, value: amount) in held.entries)
      if (amount != 0)
        movement(
          MovementKind.allocation,
          amount,
          from: Pocket.unallocated,
          to: pocket,
        ),
    ...then,
  ]);
}

bool isEnabled(WidgetTester tester, String label) =>
    tester.getSemantics(find.text(label)).flagsCollection.isEnabled ==
    Tristate.isTrue;
