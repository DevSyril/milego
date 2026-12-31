import 'dart:io';

import 'package:budget_storage/budget_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Runs a write and says so when it fails. True when it is saved.
Future<bool> trySaving(BuildContext context, Future<void> Function() write) =>
    trySavingWith(ScaffoldMessenger.of(context), write);

/// For a write that may end after its screen is gone.
Future<bool> trySavingWith(
  ScaffoldMessengerState messenger,
  Future<void> Function() write,
) async {
  try {
    await write();
    return true;
  } catch (e) {
    final isStorage = e is StorageException || e is FileSystemException;
    if (messenger.mounted) {
      messenger
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              isStorage
                  ? "Ce n'est pas enregistré. Vérifie qu'il reste de la place "
                        'sur ton téléphone.'
                  : "Ce n'est pas enregistré. Réessaie.",
            ),
          ),
        );
    }
    if (!isStorage) rethrow;
    return false;
  }
}
