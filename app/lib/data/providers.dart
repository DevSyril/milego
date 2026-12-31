import 'dart:io';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'key_store.dart';
import 'launcher.dart';
import 'media_files.dart';

final keyStoreProvider = Provider<DatabaseKeyStore>((_) => SecureKeyStore());

final databaseFileProvider = FutureProvider<File>((_) async {
  final dir = await getApplicationSupportDirectory();
  return File(p.join(dir.path, 'budget.db'));
});

final launchProvider = FutureProvider<LaunchResult>((ref) async {
  final keys = ref.watch(keyStoreProvider);
  final file = await ref.watch(databaseFileProvider.future);
  final result = await launch(file: file, keys: keys);
  if (result is LaunchReady) {
    if (!ref.mounted) {
      await result.close();
    } else {
      ref.onDispose(result.close);
      try {
        await sweepMedia(file, await result.repository.load());
      } on Exception {
        // What is left only takes some room, until the next launch.
      }
    }
  }
  return result;
});

/// Only read below [launchProvider], once the budget is open.
final repositoryProvider = Provider<BudgetRepository>(
  (ref) => (ref.watch(launchProvider).requireValue as LaunchReady).repository,
);

final snapshotProvider = StreamProvider<BudgetSnapshot>(
  (ref) => ref.watch(repositoryProvider).watch(),
);

/// Whether the user has nothing yet.
bool isEmptyBudget(BudgetSnapshot s) =>
    s.journal.movements.isEmpty &&
    s.envelopes.isEmpty &&
    s.archivedEnvelopes.isEmpty;

final newIdProvider = Provider<NewId>((_) => const Uuid().v4);
