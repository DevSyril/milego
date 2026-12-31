import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/dates.dart';
import '../../core/milego_icons.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../project/project_view.dart';
import 'setup_plan.dart';

/// How far a deadline can be.
const _maxYears = 30;

/// Name, target, deadline and planned contribution of a project.
class ProjectFields extends ConsumerWidget {
  const ProjectFields({
    required this.draft,
    required this.onChanged,
    this.editing,
    super.key,
  });

  final ProjectDraft draft;
  final ValueChanged<ProjectDraft> onChanged;

  /// Its money and its suspensions count in what is advised.
  final Project? editing;

  Future<void> _pickDeadline(BuildContext context, Day today) async {
    final first = today.addDays(1);
    final current = draft.deadline ?? today.addMonths(6);
    final initial = current < first ? first : current;
    DateTime date(Day d) => DateTime(d.year, d.month, d.day);
    final last = Day(today.year + _maxYears, 12, 31);
    final picked = await showDatePicker(
      context: context,
      initialDate: date(initial),
      firstDate: date(first),
      // An imported project may hold a further date.
      lastDate: date(initial > last ? initial : last),
    );
    if (picked == null || !context.mounted) return;
    onChanged(
      draft.copyWith(deadline: Day(picked.year, picked.month, picked.day)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final journal =
        (ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty).journal;
    final deadline = draft.deadline;
    final needed = deadline == null || draft.target == 0
        ? null
        : neededText(
            editing?.copyWith(target: draft.target, deadline: deadline) ??
                draft.build(today: today, newId: () => 'draft'),
            journal,
            today,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          initialValue: draft.name,
          maxLength: 40,
          buildCounter: quietCounter,
          style: context.text.titleMedium,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Ton projet',
            hintText: 'Moto, terrain, études…',
          ),
          onChanged: (v) => onChanged(draft.copyWith(name: v)),
        ),
        const SizedBox(height: 12),
        AmountField(
          label: 'Montant à réunir',
          initial: draft.target,
          onChanged: (v) => onChanged(draft.copyWith(target: v)),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _pickDeadline(context, today),
          icon: const Icon(MilegoIcons.calendar, size: 20),
          label: Text(
            deadline == null
                ? 'Choisir une échéance'
                : 'Échéance : ${formatDate(deadline, today: today)}',
          ),
        ),
        const SizedBox(height: 12),
        AmountField(
          label: 'Cotisation par mois',
          initial: draft.monthly,
          onChanged: (v) => onChanged(draft.copyWith(monthly: v)),
        ),
        if (needed != null) ...[
          const SizedBox(height: 8),
          Text(needed, style: context.text.bodyMedium),
        ],
      ],
    );
  }
}
