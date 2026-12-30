import 'package:budget_storage/budget_storage.dart';

/// Notes something the user did. Losing it must never bother them.
Future<void> noteUsage(BudgetRepository repository, UsageEvent event) async {
  try {
    await repository.recordUsage(event);
  } on StorageException {
    return;
  }
}
