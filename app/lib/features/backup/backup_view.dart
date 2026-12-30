import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../data/backup_files.dart';

const minPasswordLength = 8;

String backupFileName(Day today) => 'milego-$today.milego';

/// What a backup holds, before it replaces anything.
final class BackupPreview {
  BackupPreview(BudgetSnapshot s)
    : exportedOn = s.settings.exportedOn,
      movements = s.journal.movements.length,
      total = s.journal.total;

  final Day? exportedOn;
  final int movements;
  final int total;

  String title(Day today) => switch (exportedOn) {
    null => 'Sauvegarde sans date',
    final day => 'Sauvegarde du ${formatDate(day, today: today)}',
  };

  String get content =>
      '$movements ${movements > 1 ? 'mouvements' : 'mouvement'}, '
      '${formatFrancs(total)}';
}

/// Why a file cannot be used, in words.
String backupErrorText(Object error) => switch (error) {
  BackupTooLarge() || BackupException(error: BackupError.notABackup) =>
    "Ce fichier n'est pas une sauvegarde Milego.",
  BackupException(error: BackupError.unsupportedVersion) =>
    "Cette sauvegarde vient d'une version plus récente. Mets Milego à jour.",
  BackupException(error: BackupError.wrongPasswordOrDamaged) =>
    'Mot de passe incorrect, ou fichier abîmé.',
  _ => "Le fichier ne s'ouvre pas. Réessaie.",
};
