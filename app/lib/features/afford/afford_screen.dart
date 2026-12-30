import 'dart:async';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/bottom_action.dart';
import '../../core/dates.dart';
import '../../core/money.dart';
import '../../core/saving.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/providers.dart';
import '../../data/usage.dart';
import '../entry/entry_order.dart';
import '../entry/entry_screen.dart';
import '../entry/overspend.dart';
import '../project/project_view.dart';
import 'afford_view.dart';

/// Days before a postponed purchase comes back.
const _reflectionDays = 2;

/// "Can I afford it?": answers while the user types.
class AffordScreen extends ConsumerStatefulWidget {
  const AffordScreen({this.postponed, super.key});

  final PostponedPurchase? postponed;

  @override
  ConsumerState<AffordScreen> createState() => _AffordScreenState();
}

class _AffordScreenState extends ConsumerState<AffordScreen> {
  late int _price = widget.postponed?.price ?? 0;
  late String _name = widget.postponed?.name ?? '';
  late String? _envelopeId = widget.postponed?.envelopeId;
  bool _hasChanged = false;
  bool _saving = false;

  /// Whether this opening already counts as a use.
  bool _isCounted = false;

  /// What the user is reading.
  AffordAnswer? _shown;

  String? get _note => _name.trim().isEmpty ? null : _name.trim();

  Envelope? _envelopeIn(BudgetSnapshot s) =>
      s.envelopes.where((e) => e.id == _envelopeId).firstOrNull;

  Future<void> _run(Future<void> Function() action) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _buy() => _run(() async {
    final repository = ref.read(repositoryProvider);
    final today = ref.read(todayProvider);
    final s = await repository.load();
    final envelope = _envelopeIn(s);
    if (envelope == null || !mounted) return;
    final answer = affordAnswerOf(s, envelope, _price, today);
    if (!answer.canBuy || !answer.sameAs(_shown!)) {
      setState(() => _hasChanged = true);
      return;
    }
    final postponed = widget.postponed;
    final movements = buy(
      plan: answer.plan,
      envelope: envelope,
      project: followedProject(s),
      on: today,
      note: _note,
      newId: ref.read(newIdProvider),
    );
    final saved = await trySaving(
      context,
      () => repository.recordPurchase(movements, postponedId: postponed?.id),
    );
    if (!saved) return;
    // Not timed: it takes a decision, not only typing.
    unawaited(noteUsage(repository, UsageEvent(UsageKind.entry, today)));
    final after = await repository.load();
    if (!mounted) return;
    showUndo(
      context,
      answer.overWeek > 0
          ? '${envelope.name} : ${formatFrancs(answer.overWeek)} de plus que '
                'la semaine. $laterWeeksText.'
          : expenseEffect(after, envelope, today),
      () => repository.revert(
        undo: [movements.first.operationId],
        postponed: postponed,
      ),
    );
    Navigator.pop(context);
  });

  Future<void> _postpone(Envelope envelope) => _run(() async {
    final repository = ref.read(repositoryProvider);
    final today = ref.read(todayProvider);
    final before = widget.postponed;
    final wish = PostponedPurchase(
      id: before?.id ?? ref.read(newIdProvider)(),
      name: _note,
      price: _price,
      envelopeId: envelope.id,
      remindOn: today.addDays(_reflectionDays),
    );
    final saved = await trySaving(context, () => repository.postpone(wish));
    if (!saved || !mounted) return;
    showUndo(
      context,
      'On en reparle le ${formatDate(wish.remindOn, today: today)}.',
      () => before == null
          ? repository.dropPostponed(wish.id)
          : repository.postpone(before),
    );
    Navigator.pop(context);
  });

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final text = Theme.of(context).textTheme;
    final envelope = _envelopeIn(s);
    final answer = _shown = envelope == null || _price == 0
        ? null
        : affordAnswerOf(s, envelope, _price, today);
    if (answer != null && !_isCounted) {
      _isCounted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        noteUsage(
          ref.read(repositoryProvider),
          UsageEvent(UsageKind.afford, today),
        );
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Je peux me l'offrir ?")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AmountField(
              label: 'Prix',
              initial: _price,
              autofocus: widget.postponed == null,
              onChanged: (v) => setState(() {
                _price = v;
                _hasChanged = false;
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _name,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Quoi ? (facultatif)',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => _name = v,
            ),
            Text('Dans quelle enveloppe ?', style: text.titleMedium),
            Wrap(
              spacing: 8,
              children: [
                for (final e in envelopesByUse(s, today))
                  ChoiceChip(
                    label: Text(e.name),
                    selected: e.id == _envelopeId,
                    onSelected: (_) => setState(() {
                      _envelopeId = e.id;
                      _hasChanged = false;
                    }),
                  ),
              ],
            ),
            if (answer != null) ...[
              const SizedBox(height: 24),
              Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_hasChanged)
                      Text(
                        'Ton budget a changé. Voici la nouvelle réponse :',
                        style: text.bodyLarge,
                      ),
                    Text(answer.title, style: text.headlineSmall),
                    const SizedBox(height: 4),
                    for (final line in answer.lines)
                      Text(line, style: text.bodyLarge),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: BottomAction(
        label: "Enregistrer l'achat",
        onPressed: (answer?.canBuy ?? false) && !_saving ? _buy : null,
        secondaryLabel: 'Y repenser',
        onSecondary: answer != null && !_saving
            ? () => _postpone(envelope!)
            : null,
      ),
    );
  }
}
