import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation.dart';
import '../../core/today.dart';
import '../../data/launcher.dart';
import '../../data/providers.dart';
import '../backup/import_screen.dart';

enum OpeningProblem {
  /// Lost key or damaged file.
  unreadable,

  /// The phone vault does not answer.
  vault,

  /// A passing problem, such as a full phone.
  storage,
}

/// Shown when the budget cannot be opened. Nothing is erased from here.
class RecoveryScreen extends ConsumerWidget {
  const RecoveryScreen(this.problem, {super.key});

  final OpeningProblem problem;

  Future<void> _startOver(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Repartir de zéro ?'),
        content: const Text(
          "Tu recommences un budget vide. L'ancien fichier reste sur ce "
          "téléphone, mais l'appli ne peut pas le lire.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Mettre de côté et repartir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    // Opening again replaces this screen, and its ref with it.
    final container = ProviderScope.containerOf(context, listen: false);
    final file = await container.read(databaseFileProvider.future);
    // The phone vault may work again: the budget shows up by itself then.
    container.invalidate(launchProvider);
    if (await container.read(launchProvider.future) is LaunchReady) return;
    await setAsideDatabase(file, container.read(todayProvider));
    container.invalidate(launchProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 48),
            Icon(
              Icons.lock_outline,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text("Ton budget ne s'ouvre pas", style: text.headlineSmall),
            const SizedBox(height: 12),
            Text(switch (problem) {
              OpeningProblem.unreadable =>
                'Le fichier est abîmé, ou sa clé a disparu de ce '
                    "téléphone. Rien n'a été effacé.",
              OpeningProblem.vault =>
                'Le coffre de ton téléphone ne répond pas. Redémarre-le, '
                    "puis réessaie. Rien n'a été effacé.",
              OpeningProblem.storage =>
                "Vérifie qu'il reste de la place sur ton téléphone, puis "
                    "réessaie. Rien n'a été effacé.",
            }, style: text.bodyLarge),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => ref.invalidate(launchProvider),
              child: const Text('Réessayer'),
            ),
            if (problem != OpeningProblem.storage) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () =>
                    openScreen(context, const ImportScreen(isRecovering: true)),
                child: const Text('Importer une sauvegarde'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _startOver(context, ref),
                child: const Text('Repartir de zéro'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
