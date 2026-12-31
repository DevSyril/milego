import 'dart:io';
import 'dart:typed_data';

import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Years of budget with the photos of the projects. Anything bigger is another
/// kind of file, or would not fit in memory.
const maxBackupBytes = 64 * 1024 * 1024;

final class BackupTooLarge implements Exception {
  const BackupTooLarge();
}

/// The files the user keeps outside the app.
abstract interface class BackupFiles {
  /// False when the user gives up.
  Future<bool> save(String name, Uint8List bytes);

  /// Null when the user gives up. Throws [BackupTooLarge].
  Future<Uint8List?> pick();
}

abstract interface class BackupCodec {
  Future<Uint8List> encode(BackupContent content, String password);

  /// Throws [BackupException].
  Future<BackupContent> decode(Uint8List bytes, String password);
}

final backupFilesProvider = Provider<BackupFiles>((_) => AndroidBackupFiles());
final backupCodecProvider = Provider<BackupCodec>((_) => _EncryptedCodec());

final class _EncryptedCodec implements BackupCodec {
  @override
  Future<Uint8List> encode(BackupContent content, String password) =>
      encodeBackup(content, password);

  @override
  Future<BackupContent> decode(Uint8List bytes, String password) =>
      decodeBackup(bytes, password);
}

final class AndroidBackupFiles implements BackupFiles {
  @override
  Future<bool> save(String name, Uint8List bytes) async {
    final path = await FlutterFileDialog.saveFile(
      params: SaveFileDialogParams(
        fileName: name,
        data: bytes,
        mimeTypesFilter: const ['application/octet-stream'],
      ),
    );
    return path != null;
  }

  @override
  Future<Uint8List?> pick() async {
    final path = await FlutterFileDialog.pickFile(
      params: const OpenFileDialogParams(),
    );
    return path == null ? null : readPickedCopy(File(path));
  }
}

/// Reads the copy Android made for the app, then deletes it with the folder
/// made for it.
Future<Uint8List> readPickedCopy(File copy) async {
  try {
    if (await copy.length() > maxBackupBytes) throw const BackupTooLarge();
    return await copy.readAsBytes();
  } finally {
    await copy.delete();
    final folder = copy.parent;
    if (await folder.list().isEmpty) await folder.delete();
  }
}
