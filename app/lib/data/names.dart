import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

/// Archived pockets keep their name.
String pocketName(BudgetSnapshot s, Pocket pocket) {
  final name = switch (pocket.kind) {
    PocketKind.unallocated => 'À répartir',
    PocketKind.envelope => [
      ...s.envelopes,
      ...s.archivedEnvelopes,
    ].where((e) => e.id == pocket.id).firstOrNull?.name,
    PocketKind.reserve => [
      ...s.reserves,
      ...s.archivedReserves,
    ].where((r) => r.id == pocket.id).firstOrNull?.name,
    PocketKind.project =>
      s.projects.where((p) => p.id == pocket.id).firstOrNull?.name,
  };
  return name ?? 'Poche supprimée';
}
