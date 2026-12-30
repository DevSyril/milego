import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import 'masking.dart';
import 'saving.dart';

/// Says what just happened and lets the user take it back for 6 seconds.
void showUndo(
  BuildContext context,
  String message,
  Future<void> Function() undo,
) {
  final messenger = ScaffoldMessenger.of(context);
  // The message often shows over the home screen.
  final settings = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(snapshotProvider).value?.settings;
  final isMasked = settings?.hidesAmounts ?? false;
  messenger
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: AmountMask(isOn: isMasked, child: AmountText(message)),
        duration: const Duration(seconds: 6),
        persist: false,
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () => trySavingWith(messenger, undo),
        ),
      ),
    );
}
