import 'package:material_ui/material_ui.dart';

/// Says what just happened and lets the user take it back for 6 seconds.
void showUndo(
  BuildContext context,
  String message,
  Future<void> Function() undo,
) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 6),
        persist: false,
        action: SnackBarAction(label: 'Annuler', onPressed: undo),
      ),
    );
}
