import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bottom_action.dart';
import '../../core/today.dart';
import '../../data/backup_files.dart';
import '../../data/providers.dart';
import 'backup_view.dart';
import 'password_field.dart';

/// Saves the whole budget in a file that only a password opens.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  String _password = '';
  String _repeated = '';
  bool _understood = false;
  bool _working = false;
  bool _failed = false;

  int get _missing => minPasswordLength - _password.length;

  Future<void> _export() async {
    if (_working) return;
    setState(() {
      _working = true;
      _failed = false;
    });
    final repository = ref.read(repositoryProvider);
    final files = ref.read(backupFilesProvider);
    final codec = ref.read(backupCodecProvider);
    final today = ref.read(todayProvider);
    final password = _password;
    try {
      final s = await repository.load();
      final bytes = await codec.encode(
        s.withSettings(s.settings.copyWith(exportedOn: today)),
        password,
      );
      // A backup nobody can read would be worse than none.
      await codec.decode(bytes, password);
      if (!await files.save(backupFileName(today), bytes)) return;
      try {
        await repository.markExported(today);
      } on StorageException {
        // The file is safe: the reminder will only come back too early.
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ton budget est sauvegardé.')),
      );
      Navigator.pop(context);
    } on Exception {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final differs = _repeated.isNotEmpty && _repeated != _password;
    final isReady =
        _missing <= 0 && _repeated == _password && _understood && !_working;
    return Scaffold(
      appBar: AppBar(title: const Text('Sauvegarder mon budget')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Tout ton budget va dans un fichier chiffré. Garde-le ailleurs '
              'que sur ce téléphone : tu le retrouveras si tu le perds.',
            ),
            const SizedBox(height: 16),
            PasswordField(
              label: 'Mot de passe',
              error: _password.isNotEmpty && _missing > 0
                  ? 'Encore $_missing ${_missing > 1 ? 'caractères' : 'caractère'}'
                  : null,
              onChanged: (v) => setState(() => _password = v),
            ),
            const SizedBox(height: 16),
            PasswordField(
              label: 'Le même, encore une fois',
              error: differs ? 'Les deux sont différents' : null,
              onChanged: (v) => setState(() => _repeated = v),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _understood,
              onChanged: (v) => setState(() => _understood = v ?? false),
              title: const Text(
                "J'ai compris que personne ne peut retrouver ce mot de passe.",
              ),
            ),
            if (_working) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(
                semanticsLabel: 'Sauvegarde en cours',
              ),
            ],
            if (_failed) ...[
              const SizedBox(height: 16),
              Text(
                "La sauvegarde n'est pas enregistrée. Réessaie.",
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: BottomAction(
        label: 'Créer la sauvegarde',
        onPressed: isReady ? _export : null,
      ),
    );
  }
}
