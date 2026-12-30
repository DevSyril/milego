import 'dart:io';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:path/path.dart' as p;

import 'key_store.dart';

export 'key_store.dart' show DatabaseKeyStore;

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
  final String key;
  if (await file.exists()) {
    final String? stored;
    try {
      stored = await keys.read();
    } catch (_) {
      return LaunchVaultFailure();
    }
    if (stored == null) return LaunchUnreadable();
    key = stored;
  } else {
    // Stored first: a database whose key is lost can never be read again.
    key = await _readOrNull(keys) ?? await _createKey(keys);
  }

  BudgetDatabase? db;
  try {
    db = await openBudgetDatabase(file, key: key);
    final ready = LaunchReady(db);
    // Damaged pages only show up when they are read.
    await ready.repository.load();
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

/// Without a database there is nothing to protect: an unreadable key can be
/// replaced.
Future<String?> _readOrNull(DatabaseKeyStore keys) async {
  try {
    return await keys.read();
  } catch (_) {
    return null;
  }
}

Future<String> _createKey(DatabaseKeyStore keys) async {
  final key = generateDatabaseKey();
  await keys.write(key);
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
  for (final suffix in ['-wal', '-shm', '-journal', '']) {
    final part = File('${file.path}$suffix');
    if (await part.exists()) await part.rename('$target$suffix');
  }
  return File(target);
}

/// Undoes [setAsideDatabase], unless another budget took the place.
Future<void> putBackDatabase(File file, File aside) async {
  if (await file.exists()) return;
  for (final suffix in ['-wal', '-shm', '-journal', '']) {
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
