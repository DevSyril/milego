import 'dart:io';
import 'dart:math';

import 'package:drift/isolate.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'database.dart';

const _notADatabase = 26;

sealed class StorageException implements Exception {}

/// The key does not match the file, or the file is damaged.
final class WrongKeyException extends StorageException {
  @override
  String toString() => 'The budget database cannot be read with this key';
}

/// The SQLite library in use cannot encrypt.
final class CipherMissingException extends StorageException {
  @override
  String toString() => 'SQLite was loaded without encryption support';
}

/// A random 256-bit key, in hexadecimal.
String generateDatabaseKey() {
  final random = Random.secure();
  return [
    for (var i = 0; i < 32; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

/// Opens [file], creating it if needed, with a [key] of 64 hex characters.
Future<BudgetDatabase> openBudgetDatabase(
  File file, {
  required String key,
}) async {
  if (!RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(key) || key.length != 64) {
    throw ArgumentError('The database key must be 64 hexadecimal characters');
  }
  final db = BudgetDatabase(
    NativeDatabase.createInBackground(file, setup: _keySetup(key)),
  );
  try {
    await db.customSelect('SELECT count(*) FROM sqlite_master').get();
    return db;
  } catch (e) {
    await db.close();
    final cause = e is DriftRemoteException ? e.remoteCause : e;
    if (cause is SqliteException && cause.resultCode == _notADatabase) {
      throw WrongKeyException();
    }
    if (cause is CipherMissingException) throw cause;
    rethrow;
  }
}

/// Deletes the database and the files SQLite keeps next to it.
Future<void> deleteBudgetFiles(File file) async {
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final f = File('${file.path}$suffix');
    if (await f.exists()) await f.delete();
  }
}

/// Top-level so that the closure sent to the isolate only captures the key.
void Function(Database) _keySetup(String key) => (db) {
  // Dart may silently fall back to the system SQLite, which ignores keys.
  if (db.select('PRAGMA cipher').isEmpty) throw CipherMissingException();
  // The key is already random: "raw:" skips the slow password derivation.
  db.execute("PRAGMA key = 'raw:$key'");
  db.execute('PRAGMA foreign_keys = ON');
};
