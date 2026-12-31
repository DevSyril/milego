import 'package:budget_engine/budget_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/milego_dialog.dart';
import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/undo.dart';
import '../../data/providers.dart';
import 'move_money_screen.dart';

/// Only an empty pocket can be archived: its money finds a place first. True
/// when it is archived.
///
/// Money put back in an envelope or a reserve reopens it, but not a [project]:
/// its undo has to bring both back. The [warning] is said in any case.
Future<bool> archivePocket(
  BuildContext context,
  WidgetRef ref, {
  required Pocket pocket,
  required String name,
  required String title,
  required String consequence,
  required String action,
  required String notDone,
  required Future<void> Function() archive,
  Project? project,
  String? warning,
}) async {
  final repository = ref.read(repositoryProvider);
  final left = (await repository.load()).journal.balance(pocket);
  if (!context.mounted) return false;
  if (left < 0) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Il manque ${formatFrancs(-left)} dans $name. Ajoute cet argent '
            "d'abord.",
          ),
        ),
      );
    return false;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => MilegoDialog(
      title: title,
      content: Text(
        [
          if (left > 0)
            "Il y reste ${formatFrancs(left)}. Choisis d'abord où va cet "
                'argent.'
          else
            consequence,
          ?warning,
        ].join('\n\n'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(left > 0 ? 'Déplacer ${formatFrancs(left)}' : action),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;
  String? moved;
  if (left > 0) {
    moved = await openScreen<String>(
      context,
      MoveMoneyScreen(from: pocket, amount: left),
    );
    if (moved == null) return false;
    final rest = (await repository.load()).journal.balance(pocket);
    if (!context.mounted) return false;
    if (rest != 0) {
      showUndo(
        context,
        'Il reste ${formatFrancs(rest)} dans $name, $notDone.',
        () => repository.undoOperation(moved!),
      );
      return false;
    }
  }
  final archived = await trySaving(context, archive);
  if (archived && project != null && context.mounted) {
    showUndo(
      context,
      '$name : projet archivé.',
      () => repository.revert(undo: [?moved], project: project),
    );
  }
  return archived;
}
