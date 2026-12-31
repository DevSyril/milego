import 'dart:typed_data';

import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bottom_action.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/backup_files.dart';
import '../../data/media_files.dart';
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
  String? _error;

  int get _missing => minPasswordLength - _password.length;

  Future<void> _export() async {
    if (_working) return;
    setState(() {
      _working = true;
      _error = null;
    });
    final repository = ref.read(repositoryProvider);
    final files = ref.read(backupFilesProvider);
    final codec = ref.read(backupCodecProvider);
    final media = ref.read(mediaFilesProvider);
    final today = ref.read(todayProvider);
    final password = _password;
    try {
      final s = await repository.load();
      final photos = <String, Uint8List>{};
      for (final m in s.shownMedia) {
        if (m.kind != MediaKind.photo) continue;
        // One that is gone does not stop the rest.
        if (await media.read(m.id) case final bytes?) photos[m.id] = bytes;
      }
      final bytes = await codec.encode(
        BackupContent(
          s.withSettings(s.settings.copyWith(exportedOn: today)),
          photos,
        ),
        password,
      );
      if (bytes.length > maxBackupBytes) throw const BackupTooLarge();
      // A backup nobody can read would be worse than none.
      await codec.decode(bytes, password);
      if (!await files.save(backupFileName(today), bytes)) return;
      try {
        await repository.markExported(today);
      } on StorageException {
        // The file is safe: the reminder will only come back too early.
      }
      if (!mounted) return;
      Touch.saved();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ton budget est sauvegardé.')),
      );
      Navigator.pop(context);
    } on BackupTooLarge {
      _fail(
        'Tes photos sont trop lourdes pour une sauvegarde. Retires-en '
        'quelques-unes.',
      );
    } on Exception {
      _fail("La sauvegarde n'est pas enregistrée. Réessaie.");
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _fail(String error) {
    if (mounted) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final hasVideos =
        ref
            .watch(snapshotProvider)
            .value
            ?.shownMedia
            .any((m) => m.kind == MediaKind.video) ??
        false;
    final differs = _repeated.isNotEmpty && _repeated != _password;
    final isReady =
        _missing <= 0 && _repeated == _password && _understood && !_working;
    return MilegoPage(
      title: 'Sauvegarder mon budget',
      bottom: BottomAction(
        label: 'Créer la sauvegarde',
        onPressed: isReady ? _export : null,
      ),
      children: [
        Text(
          'Tout ton budget va dans un fichier chiffré. Garde-le ailleurs '
          'que sur ce téléphone : tu le retrouveras si tu le perds.',
          style: context.text.bodyLarge!.copyWith(
            color: context.colors.softInk,
          ),
        ),
        if (hasVideos) ...[
          const SizedBox(height: 12),
          Text(
            'Les photos de tes projets sont dans la sauvegarde, pas les '
            'vidéos.',
            style: context.text.bodyLarge,
          ),
        ],
        const SizedBox(height: 12),
        PasswordField(
          label: 'Mot de passe',
          error: _password.isNotEmpty && _missing > 0
              ? 'Encore $_missing ${_missing > 1 ? 'caractères' : 'caractère'}'
              : null,
          onChanged: (v) => setState(() => _password = v),
        ),
        const SizedBox(height: 12),
        PasswordField(
          label: 'Le même, encore une fois',
          error: differs ? 'Les deux sont différents' : null,
          onChanged: (v) => setState(() => _repeated = v),
        ),
        const SizedBox(height: 12),
        Material(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(Radii.card),
          clipBehavior: Clip.antiAlias,
          child: CheckboxListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            controlAffinity: ListTileControlAffinity.leading,
            checkboxScaleFactor: checkboxScale,
            value: _understood,
            onChanged: (v) => setState(() => _understood = v ?? false),
            title: const Text(
              "J'ai compris que personne ne peut retrouver ce mot de passe.",
            ),
          ),
        ),
        if (_working) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(semanticsLabel: 'Sauvegarde en cours'),
        ],
        if (_error case final error?) ...[
          const SizedBox(height: 12),
          Panel(child: ErrorLine(child: Text(error))),
        ],
      ],
    );
  }
}
