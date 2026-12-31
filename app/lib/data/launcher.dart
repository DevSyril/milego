import 'dart:io';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:path/path.dart' as p;

import 'key_store.dart';
import 'media_files.dart';

export 'key_store.dart' show DatabaseKeyStore;

/// Every file of a budget. The one ending in `-key` names the slot of its
/// key, when it is not the default one.
const _suffixes = ['-wal', '-shm', '-journal', '-key', ''];

const _damagedFile = 11;
const _maxUsualDays = 62;

sealed class LaunchResult {}

final class LaunchReady extends LaunchResult {
  LaunchReady(BudgetDatabase db)
    : repository = BudgetRepository(db),
      close = db.close;

  final BudgetRepository repository;
  final Future<void> Function() close;
}

/// The key is missing or wrong, or the file is damaged. Nothing was changed.
final class LaunchUnreadable extends LaunchResult {}

/// The phone vault did not give the key back. It may work again later.
final class LaunchVaultFailure extends LaunchResult {}

/// Opens the budget, or creates it on the first launch.
Future<LaunchResult> launch({
  required File file,
  required DatabaseKeyStore keys,
}) async {
  final slotFile = File('${file.path}-key');
  final slot = await slotFile.exists()
      ? await slotFile.readAsString()
      : defaultKeySlot;
  final String key;
  if (await file.exists()) {
    final String? stored;
    try {
      stored = await keys.read(slot: slot);
    } catch (_) {
      return LaunchVaultFailure();
    }
    if (stored == null) return LaunchUnreadable();
    key = stored;
  } else {
    // Stored first: a database whose key is lost can never be read again.
    key = await _newDatabaseKey(keys, slot, slotFile);
  }

  BudgetDatabase? db;
  try {
    db = await openBudgetDatabase(file, key: key);
    final ready = LaunchReady(db);
    // Damaged pages only show up when they are read.
    final s = await ready.repository.load();
    try {
      await sweepMedia(file, s);
    } on FileSystemException {
      // What is left only takes some room, until the next launch.
    }
    return ready;
  } on StorageException catch (e) {
    await db?.close();
    final unreadable =
        e is WrongKeyException ||
        e is DatabaseException && e.resultCode == _damagedFile;
    if (!unreadable) rethrow;
    return LaunchUnreadable();
  }
}

/// A key that cannot be read may still open a budget set aside: it is never
/// replaced, the new one goes to a slot of its own.
Future<String> _newDatabaseKey(
  DatabaseKeyStore keys,
  String slot,
  File slotFile,
) async {
  try {
    if (await keys.read(slot: slot) case final stored?) return stored;
  } catch (_) {
    final key = generateDatabaseKey();
    final ownSlot = '${defaultKeySlot}_${key.substring(0, 8)}';
    await keys.write(key, slot: ownSlot);
    await slotFile.writeAsString(ownSlot, flush: true);
    return key;
  }
  final key = generateDatabaseKey();
  await keys.write(key, slot: slot);
  return key;
}

/// Renames an unreadable database, so that the app can start again without
/// destroying anything. Returns where it went.
Future<File> setAsideDatabase(File file, Day today) async {
  final base = p.join(
    file.parent.path,
    '${p.basenameWithoutExtension(file.path)}-$today',
  );
  var target = '$base.unreadable.db';
  for (var n = 2; await File(target).exists(); n++) {
    target = '$base-$n.unreadable.db';
  }
  for (final suffix in _suffixes) {
    final part = File('${file.path}$suffix');
    if (await part.exists()) await part.rename('$target$suffix');
  }
  return File(target);
}

/// Undoes [setAsideDatabase], once the new budget failed to open: what is
/// left of it is empty.
Future<void> putBackDatabase(File file, File aside) async {
  for (final suffix in _suffixes) {
    final failed = File('${file.path}$suffix');
    if (await failed.exists()) await failed.delete();
  }
  for (final suffix in _suffixes) {
    final part = File('${aside.path}$suffix');
    if (await part.exists()) await part.rename('${file.path}$suffix');
  }
}

/// Deletes the files [setAsideDatabase] kept next to [file].
void deleteSetAsideDatabases(File file) {
  final dir = file.parent;
  if (!dir.existsSync()) return;
  final prefix = '${p.basenameWithoutExtension(file.path)}-';
  for (final f in dir.listSync().whereType<File>()) {
    final name = p.basename(f.path);
    if (name.startsWith(prefix) && name.contains('.unreadable.db')) {
      f.deleteSync();
    }
  }
}

/// A phone clock set far ahead would close periods that are not over.
bool isSuspiciousJump(Day? closedThrough, Day today) =>
    closedThrough != null && today.daysSince(closedThrough) > _maxUsualDays;
