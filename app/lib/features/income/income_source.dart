import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

/// Where money may come from. Kept as the note of the income.
const incomeSources = [
  'Salaire',
  'Petits boulots',
  'Vente',
  'Famille',
  'Autre',
];

/// The source of the last income recorded, null when it had none.
String? lastSource(BudgetSnapshot s) {
  final last = s.journal.movements
      .where((m) => m.kind == MovementKind.income)
      .lastOrNull
      ?.note;
  return incomeSources.contains(last) ? last : null;
}
