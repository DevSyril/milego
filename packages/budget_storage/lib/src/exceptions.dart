import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';
import 'package:sqlite3/common.dart';

const _notADatabase = 26;

/// Never contains keys, amounts, names or notes.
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

/// Any other SQLite error, reduced to its result code: 11 means a damaged
/// file, 13 a full disk and 19 a broken constraint.
final class DatabaseException extends StorageException {
  DatabaseException(this.resultCode);
  final int resultCode;

  @override
  String toString() => 'Budget database error $resultCode';
}

/// Null when [error] does not come from the database.
StorageException? storageExceptionFrom(Object error) => switch (error) {
  StorageException() => error,
  SqliteException(resultCode: _notADatabase) => WrongKeyException(),
  SqliteException(:final resultCode) => DatabaseException(resultCode),
  DriftRemoteException(:final remoteCause) =>
    storageExceptionFrom(remoteCause) ?? DatabaseException(1),
  DriftWrappedException(:final cause?) => storageExceptionFrom(cause),
  CouldNotRollBackException(:final cause) =>
    storageExceptionFrom(cause) ?? DatabaseException(1),
  _ => null,
};
