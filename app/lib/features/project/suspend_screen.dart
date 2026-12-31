import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bottom_action.dart';
import '../../core/dates.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import 'project_view.dart';

/// When [project] stops, and when it starts again by itself.
class SuspendScreen extends ConsumerStatefulWidget implements Rises {
  const SuspendScreen(this.project, {super.key});

  final Project project;

  @override
  ConsumerState<SuspendScreen> createState() => _SuspendScreenState();
}

class _SuspendScreenState extends ConsumerState<SuspendScreen> {
  late final _editing = widget.project.suspensionOn(ref.read(todayProvider));
  late Day _start = _editing?.start ?? ref.read(todayProvider);
  late Day? _until = _editing?.until;
  bool _saving = false;

  Future<Day?> _pick(Day? current, {required Day first}) async {
    // The picker refuses a date out of its bounds: the one chosen before may be
    // over since midnight, or further than what is offered.
    final initial = current == null || current < first ? first : current;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(first.year, first.month, first.day),
      lastDate: DateTime(max(first.year + 5, initial.year), 12, 31),
    );
    return picked == null || !mounted
        ? null
        : Day(picked.year, picked.month, picked.day);
  }

  Future<void> _pickStart(Day today) async {
    final picked = await _pick(_start, first: today);
    if (picked == null) return;
    setState(() {
      _start = picked;
      if (_until case final until? when until <= picked) _until = null;
    });
  }

  Future<void> _pickUntil(Day today) async {
    final first = (_start > today ? _start : today).addDays(1);
    final picked = await _pick(_until, first: first);
    if (picked != null) setState(() => _until = picked);
  }

  Future<void> _save(Project changed) async {
    if (_saving) return;
    setState(() => _saving = true);
    final repository = ref.read(repositoryProvider);
    try {
      final saved = await trySaving(
        context,
        () => repository.saveProject(changed),
      );
      if (!saved || !mounted) return;
      Touch.saved();
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final text = context.text;
    final hasStarted = _editing != null && _editing.start < today;
    // The screen may have stayed open over midnight.
    final start = _start < today && !hasStarted ? today : _start;
    final until = _until;
    final changed = until == null || until <= start || until <= today
        ? null
        : widget.project.suspend(start, until, today: today);
    final arrival = changed == null
        ? null
        : forecastProject(changed, s.journal, today).arrival;

    return MilegoPage(
      title: _editing == null
          ? 'Suspendre le projet'
          : 'Modifier la suspension',
      isClosing: true,
      bottom: BottomAction(
        label: _editing == null ? 'Suspendre' : 'Enregistrer',
        onPressed: changed == null || _saving ? null : () => _save(changed),
      ),
      children: [
        Text(
          'Pendant ce temps, ${projectNameIn(s, widget.project.pocket, today) ?? 'ton projet'} '
          'ne reçoit rien de tes revenus. Son argent ne bouge pas.',
          style: text.bodyLarge!.copyWith(color: context.colors.softInk),
        ),
        const SizedBox(height: 20),
        if (hasStarted)
          Text(
            'Commencée le ${formatDate(start, today: today)}',
            style: text.titleMedium,
          )
        else
          OutlinedButton.icon(
            onPressed: () => _pickStart(today),
            icon: const Icon(MilegoIcons.calendar, size: 20),
            label: Text('Début : ${formatDay(start, today: today)}'),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _pickUntil(today),
          icon: const Icon(MilegoIcons.calendar, size: 20),
          label: Text(
            until == null
                ? 'Choisir la date de reprise'
                : 'Reprise : ${formatDate(until, today: today)}',
          ),
        ),
        if (until != null) ...[
          const SizedBox(height: 24),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ton projet reprendra tout seul le '
                  '${formatDate(until, today: today)}.',
                  style: text.titleMedium,
                ),
                if (arrival != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Arrivée estimée : ${formatDate(arrival, today: today)}.',
                    style: text.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
