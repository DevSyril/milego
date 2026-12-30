import 'package:material_ui/material_ui.dart';

import 'saving.dart';

/// Says what just happened and lets the user take it back for 6 seconds.
void showUndo(
  BuildContext context,
  String message,
  Future<void> Function() undo,
) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 6),
        persist: false,
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () => trySavingWith(messenger, undo),
        ),
      ),
    );
}
