import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/art.dart';
import '../../core/bottom_action.dart';
import '../../core/choice.dart';
import '../../core/dates.dart';
import '../../core/layout.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import 'reserve_view.dart';

/// Creates a reserve, or changes [editing].
class ReserveForm extends ConsumerStatefulWidget implements Rises {
  const ReserveForm({this.editing, super.key});

  final Reserve? editing;

  @override
  ConsumerState<ReserveForm> createState() => _ReserveFormState();
}

class _ReserveFormState extends ConsumerState<ReserveForm> {
  late final String _id = widget.editing?.id ?? ref.read(newIdProvider)();
  late String _name = widget.editing?.name ?? '';
  late int _target = widget.editing?.target ?? 0;
  late Day? _due = widget.editing?.due;
  late Repeat _repeat = widget.editing?.repeat ?? Repeat.none;
  bool _saving = false;

  /// Null while something is missing.
  Reserve? _built() {
    final due = _due;
    if (_target == 0 || due == null) return null;
    return Reserve(
      id: _id,
      name: _name.trim(),
      target: _target,
      due: due,
      // An untouched date keeps the day it aims for.
      dueDay: due == widget.editing?.due ? widget.editing!.dueDay : null,
      repeat: _repeat,
    );
  }

  Future<void> _pickDue(Day today) async {
    final initial = switch (_due) {
      final due? when due >= today => due,
      _ => today,
    };
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 10, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() => _due = Day(picked.year, picked.month, picked.day));
  }

  Future<void> _save(Reserve r) async {
    if (_saving) return;
    setState(() => _saving = true);
    final repository = ref.read(repositoryProvider);
    try {
      final saved = await trySaving(context, () => repository.saveReserve(r));
      if (!mounted) return;
      if (saved) {
        Touch.saved();
        Navigator.pop(context);
      } else {
        setState(() => _saving = false);
      }
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final text = context.text;
    final due = _due;
    final built = _built();
    final line = built == null ? null : reserveLineOf(s, built, today);
    final dueIsValid =
        due != null && (due >= today || due == widget.editing?.due);
    const gap = SizedBox(height: 12);

    return MilegoPage(
      title: widget.editing == null
          ? 'Nouvelle réserve'
          : 'Modifier la réserve',
      isClosing: true,
      bottom: BottomAction(
        label: 'Enregistrer',
        onPressed:
            built != null && dueIsValid && _name.trim().isNotEmpty && !_saving
            ? () => _save(built)
            : null,
      ),
      children: [
        TextFormField(
          initialValue: _name,
          maxLength: 40,
          buildCounter: quietCounter,
          style: text.titleMedium,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nom',
            hintText: 'Rentrée, fête, assurance…',
          ),
          onChanged: (v) => setState(() => _name = v),
        ),
        gap,
        AmountField(
          label: 'Montant à prévoir',
          initial: _target,
          onChanged: (v) => setState(() => _target = v),
        ),
        gap,
        OutlinedButton.icon(
          onPressed: () => _pickDue(today),
          icon: const Icon(MilegoIcons.calendar, size: 20),
          label: Text(
            due == null
                ? "Choisir l'échéance"
                : 'Échéance : ${formatDate(due, today: today)}',
          ),
        ),
        const SizedBox(height: 24),
        Text('Elle revient', style: text.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (value, label) in const [
              (Repeat.none, 'Une seule fois'),
              (Repeat.quarterly, 'Tous les 3 mois'),
              (Repeat.yearly, 'Tous les ans'),
            ])
              Choice(
                label,
                isSelected: value == _repeat,
                onTap: () => setState(() => _repeat = value),
              ),
          ],
        ),
        if (line != null && !line.isComplete && !line.isPast) ...[
          const SizedBox(height: 24),
          Panel(
            child: Row(
              children: [
                if (!isLargeText(context)) ...[
                  const ArtImage(Art.reserve, size: 56),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${formatFrancs(line.share)} par mois',
                        style: text.titleLarge,
                      ),
                      Text(
                        'À mettre de côté pour être prêt à temps.',
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
