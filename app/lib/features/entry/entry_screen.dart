import 'dart:async';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/amount_pad.dart';
import '../../core/art.dart';
import '../../core/choice.dart';
import '../../core/dates.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/names.dart';
import '../../data/providers.dart';
import '../../data/usage.dart';
import 'entry_order.dart';
import 'overspend.dart';
import 'overspend_sheet.dart';

/// What the entry screen saved.
typedef SavedExpense = ({
  Movement expense,
  List<ClosingCorrection> corrections,
});

/// Opens the entry screen, then shows what the expense changed.
Future<void> enterExpense(BuildContext context, {Movement? editing}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final result = await openScreen<SavedExpense>(
    context,
    EntryScreen(editing: editing),
  );
  if (result == null || !context.mounted) return;
  final (expense: saved, :corrections) = result;

  final repository = container.read(repositoryProvider);
  final today = container.read(todayProvider);
  BudgetSnapshot s = await repository.load();
  final envelope = s.envelopes.where((e) => e.pocket == saved.from).firstOrNull;
  if (envelope == null || !context.mounted) return;
  var covers = const <String>[];
  if (missingIn(s, envelope, today) > 0) {
    covers = await showOverspendSheet(context, envelope);
    s = await repository.load();
    if (!context.mounted) return;
  }
  showUndo(
    context,
    [
      if (corrections.isNotEmpty) returnedText(s, corrections),
      expenseEffect(s, envelope, today),
    ].join(' '),
    () => repository.revert(
      undo: [...covers, if (editing == null) saved.operationId],
      replace: editing,
      closings: [for (final c in corrections) c.before],
    ),
  );
}

/// Where the money of an expense forgotten in an ended period came from.
String returnedText(BudgetSnapshot s, List<ClosingCorrection> corrections) {
  final total = corrections.fold(0, (sum, c) => sum + c.returned);
  final sources = {for (final c in corrections) pocketName(s, c.before.to!)};
  return '${formatFrancs(total)} sont revenus de ${sources.join(' et ')}.';
}

/// What is left after an expense, in one sentence.
String expenseEffect(BudgetSnapshot s, Envelope e, Day today) {
  final startDay = s.settings.startDay;
  final available = availableIn(s, e, today);
  if (available < 0) {
    return '${e.name} : il manque ${formatFrancs(-available)}.';
  }
  final pace = dailyPace(e, available, today, startDay);
  if (pace == null) {
    return '${e.name} : il reste ${formatFrancs(available)}.';
  }
  final end = e.periodOf(today, startDay).end.day;
  final until = "jusqu'au ${end == 1 ? '1er' : end}";
  return pace > 0
      ? '${e.name} : ${formatFrancs(pace)} par jour $until.'
      : '${e.name} : il reste ${formatFrancs(available)} $until.';
}

/// Type the amount, touch the envelope: the expense is saved.
class EntryScreen extends ConsumerStatefulWidget implements Rises {
  const EntryScreen({this.editing, super.key});

  final Movement? editing;

  @override
  ConsumerState<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends ConsumerState<EntryScreen> {
  late int _amount = widget.editing?.amount ?? 0;
  late Day? _date = widget.editing?.date;
  late String _note = widget.editing?.note ?? '';
  late bool _showDetails = widget.editing != null;
  bool _saving = false;
  late final DateTime _openedAt;

  @override
  void initState() {
    super.initState();
    _openedAt = ref.read(clockProvider)();
  }

  Future<void> _save(Envelope envelope) async {
    if (_saving) return;
    setState(() => _saving = true);
    final repository = ref.read(repositoryProvider);
    final editing = widget.editing;
    final note = _note.trim().isEmpty ? null : _note.trim();
    final Day date = _date ?? ref.read(todayProvider);
    try {
      final Movement movement;
      if (editing == null) {
        movement = spend(
          from: envelope.pocket,
          amount: _amount,
          on: date,
          note: note,
          newId: ref.read(newIdProvider),
        ).single;
      } else {
        movement = Movement(
          id: editing.id,
          kind: MovementKind.expense,
          date: date,
          amount: _amount,
          from: envelope.pocket,
          note: note,
          operationId: editing.operationId,
        );
      }
      if (!mounted) return;
      var corrections = const <ClosingCorrection>[];
      final saved = await trySaving(context, () async {
        if (editing == null) {
          corrections = await repository.recordExpense(movement);
        } else {
          await repository.replaceMovement(movement);
        }
      });
      if (!mounted) return;
      if (saved) {
        Touch.saved();
        if (editing == null) {
          final spentTime = ref.read(clockProvider)().difference(_openedAt);
          unawaited(
            noteUsage(
              repository,
              UsageEvent(
                UsageKind.entry,
                ref.read(todayProvider),
                millis: spentTime.isNegative ? null : spentTime.inMilliseconds,
              ),
            ),
          );
        }
        // Stays blocked: the screen is closing.
        Navigator.pop(context, (expense: movement, corrections: corrections));
      } else {
        setState(() => _saving = false);
      }
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      rethrow;
    }
  }

  Future<void> _pickDate(Day today, Day start) async {
    final initial = _date ?? today;
    final first = initial < start ? initial : start;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(first.year, first.month, first.day),
      lastDate: DateTime(today.year, today.month, today.day),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = Day(picked.year, picked.month, picked.day));
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final c = context.colors;
    final text = context.text;
    final margin = pageMargin(context);
    final editing = widget.editing;
    final envelopes = [
      ...envelopesByUse(s, today),
      if (editing != null)
        ...s.archivedEnvelopes.where((e) => e.pocket == editing.from),
    ];
    final canSave = _amount > 0 && !_saving;

    return Scaffold(
      appBar: milegoBar(
        context,
        title: editing == null ? 'Dépense' : 'Modifier la dépense',
        isClosing: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          margin,
          MediaQuery.sizeOf(context).height < 700 ? 4 : 28,
          margin,
          16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BigText(
              alignment: Alignment.center,
              child: Text(
                formatFrancs(_amount),
                style: text.displayMedium!.copyWith(
                  color: _amount == 0 ? c.softInk : null,
                ),
                semanticsLabel: 'Montant : ${formatFrancs(_amount)}',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _amount == 0
                  ? 'Tape le montant'
                  : "Touche l'enveloppe pour enregistrer",
              style: text.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final e in envelopes)
                  _EnvelopeButton(
                    e,
                    isCurrent: e.pocket == editing?.from,
                    onPressed: canSave ? () => _save(e) : null,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Unfold(
              child: _showDetails
                  ? _details(today, budgetStart(s, today))
                  : Center(
                      child: TextButton.icon(
                        onPressed: () => setState(() => _showDetails = true),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(MilegoIcons.chevronDown, size: 18),
                        label: const Text('Détails'),
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: AmountPad(
            value: _amount,
            onChanged: (v) => setState(() => _amount = v),
          ),
        ),
      ),
    );
  }

  Widget _details(Day today, Day start) {
    final date = _date ?? today;
    final yesterday = today.addDays(-1);
    final isOther = date != today && date != yesterday;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Choice(
              "Aujourd'hui",
              isSelected: date == today,
              onTap: () => setState(() => _date = today),
            ),
            if (yesterday >= start || date == yesterday)
              Choice(
                'Hier',
                isSelected: date == yesterday,
                onTap: () => setState(() => _date = yesterday),
              ),
            Choice(
              isOther ? formatDay(date, today: today) : 'Autre date',
              isSelected: isOther,
              onTap: () => _pickDate(today, start),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: _note,
          maxLength: 80,
          buildCounter: quietCounter,
          style: context.text.bodyLarge,
          decoration: const InputDecoration(labelText: 'Note'),
          onChanged: (v) => _note = v,
        ),
      ],
    );
  }
}

/// Touching it saves the expense.
class _EnvelopeButton extends StatelessWidget {
  const _EnvelopeButton(
    this.envelope, {
    required this.isCurrent,
    required this.onPressed,
  });

  final Envelope envelope;

  /// Whether the expense being changed is already there.
  final bool isCurrent;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isLarge = isLargeText(context);
    return FilledButton(
      style: buttonStyle(
        c,
        face: c.surface,
        on: c.ink,
        disabledFace: c.surface,
        minHeight: 54,
        radius: Radii.choice,
        padding: isLarge
            ? const EdgeInsets.all(8)
            : const EdgeInsets.fromLTRB(12, 8, 16, 8),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedOpacity(
            opacity: onPressed == null ? .45 : 1,
            duration: Motion.of(context, Motion.short),
            child: ArtImage(artOf(envelope.name), size: isLarge ? 28 : 34),
          ),
          const SizedBox(width: 8),
          Flexible(child: Text(envelope.name)),
          if (isCurrent) ...[
            const SizedBox(width: 6),
            const Icon(MilegoIcons.check, size: 18),
          ],
        ],
      ),
    );
  }
}
