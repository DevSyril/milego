import 'dart:io';
import 'dart:typed_data';

import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bottom_action.dart';
import '../../core/confirm_date.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/backup_files.dart';
import '../../data/launcher.dart';
import '../../data/media_files.dart';
import '../../data/providers.dart';
import '../../reminders/reminder_keeper.dart';
import 'backup_view.dart';
import 'password_field.dart';

/// Replaces the budget with a backup, once the user saw what it holds.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({this.isRecovering = false, super.key});

  /// Whether the current budget cannot be opened.
  final bool isRecovering;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  Uint8List? _bytes;
  String _password = '';
  BackupContent? _read;
  String? _error;
  bool _working = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_working) return;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      await action();
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _pick() => _run(() async {
    try {
      final bytes = await ref.read(backupFilesProvider).pick();
      if (bytes == null || !mounted) return;
      setState(() {
        _bytes = bytes;
        _read = null;
      });
    } on Exception catch (e) {
      if (mounted) setState(() => _error = backupErrorText(e));
    }
  });

  Future<void> _open() => _run(() async {
    try {
      final s = await ref.read(backupCodecProvider).decode(_bytes!, _password);
      if (mounted) setState(() => _read = s);
    } on Exception catch (e) {
      if (mounted) setState(() => _error = backupErrorText(e));
    }
  });

  Future<void> _confirm(BackupContent backup) async {
    // Asked first: a question over the undo message would hide it.
    final today = ref.read(todayProvider);
    if (isSuspiciousJump(backup.budget.settings.closedThrough, today)) {
      final confirmed = await confirmDate(
        context,
        today,
        reason: 'Ta sauvegarde est ancienne.',
      );
      if (!confirmed || !mounted) return;
    }
    await _replace(backup);
  }

  Future<void> _replace(BackupContent backup) => _run(() async {
    BudgetSnapshot? before;
    final BudgetRepository repository;
    if (widget.isRecovering) {
      try {
        repository = await _startAgain();
      } catch (_) {
        if (mounted) {
          setState(
            () => _error =
                "Ce n'est pas enregistré. Ton ancien fichier est toujours là.",
          );
        }
        return;
      }
    } else {
      repository = ref.read(repositoryProvider);
    }
    if (!mounted) return;
    final media = ref.read(mediaFilesProvider);
    final saved = await trySaving(context, () async {
      // While recovering too: the old budget may have opened after all.
      before = await repository.load();
      // The backup may hold reminders this phone never asked about.
      ref.read(permissionRequestProvider.notifier).make();
      for (final MapEntry(key: id, value: bytes) in backup.photos.entries) {
        await media.write(id, bytes);
      }
      await repository.importBudget(
        backup.budget,
        today: ref.read(todayProvider),
      );
    });
    if (!saved || !mounted) return;
    if (before case final old? when !isEmptyBudget(old)) {
      showUndo(
        context,
        'Ton budget est remplacé.',
        () => repository.replaceAll(old),
      );
    }
    Navigator.popUntil(context, (route) => route.isFirst);
  });

  /// Keeps the unreadable budget aside and opens a new one. When that fails,
  /// the old file goes back to its place: it may open another day.
  Future<BudgetRepository> _startAgain() async {
    final file = await ref.read(databaseFileProvider.future);
    // A first try may have opened it, then failed to import.
    if (ref.read(launchProvider).value case LaunchReady(:final repository)) {
      return repository;
    }
    // The phone vault may work again: nothing to set aside then.
    ref.invalidate(launchProvider);
    if (await ref.read(launchProvider.future) case LaunchReady(
      :final repository,
    )) {
      return repository;
    }
    final File aside = await setAsideDatabase(file, ref.read(todayProvider));
    try {
      ref.invalidate(launchProvider);
      final result = await ref.read(launchProvider.future);
      if (result is LaunchReady) return result.repository;
      throw StateError('The new budget does not open');
    } catch (_) {
      await putBackDatabase(file, aside);
      ref.invalidate(launchProvider);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final today = ref.watch(todayProvider);
    final replaces =
        !widget.isRecovering &&
        !isEmptyBudget(
          ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty,
        );
    final read = _read;
    return MilegoPage(
      title: 'Importer une sauvegarde',
      bottom: _bytes == null
          ? null
          : read == null
          ? BottomAction(
              label: 'Ouvrir la sauvegarde',
              onPressed: _password.isEmpty || _working ? null : _open,
            )
          : BottomAction(
              label: replaces ? 'Remplacer mon budget' : 'Retrouver ce budget',
              onPressed: _working ? null : () => _confirm(read),
            ),
      children: [
        Text(
          _bytes == null
              ? 'Choisis le fichier milego que tu as gardé.'
              : 'Fichier choisi.',
          style: text.bodyLarge,
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: _working ? null : _pick,
          child: Text(
            _bytes == null ? 'Choisir le fichier' : 'Choisir un autre',
          ),
        ),
        if (_bytes != null && read == null) ...[
          const SizedBox(height: 16),
          PasswordField(
            label: 'Mot de passe',
            onChanged: (v) => setState(() {
              _password = v;
              _error = null;
            }),
          ),
        ],
        if (read != null) ...[
          const SizedBox(height: 24),
          Panel(
            color: context.colors.mint,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  MilegoIcons.circleCheck,
                  size: 24,
                  color: context.colors.tintInk,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        BackupPreview(read.budget).title(today),
                        style: text.titleLarge!.copyWith(
                          color: context.colors.tintInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        BackupPreview(read.budget).content,
                        style: text.bodyLarge!.copyWith(
                          color: context.colors.tintInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (replaces) ...[
            const SizedBox(height: 16),
            Text(
              'Elle remplace tout ton budget actuel, sans les mélanger.',
              style: text.bodyLarge,
            ),
          ],
        ],
        if (_working) ...[
          const SizedBox(height: 16),
          const LinearProgressIndicator(semanticsLabel: 'En cours'),
        ],
        if (_error case final error?) ...[
          const SizedBox(height: 16),
          Panel(child: ErrorLine(child: Text(error))),
        ],
      ],
    );
  }
}
