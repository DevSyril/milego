import 'dart:async';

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
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/providers.dart';
import '../../data/usage.dart';
import '../entry/entry_order.dart';
import '../entry/entry_screen.dart';
import '../entry/overspend.dart';
import '../project/project_view.dart';
import 'afford_view.dart';
import 'answer_panel.dart';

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

  /// The project that completes, when it is not the main one.
  String? _projectId;
  bool _hasChanged = false;
  bool _saving = false;

  /// Whether this opening already counts as a use.
  bool _isCounted = false;

  /// Only the first answer arrives with a movement.
  bool _hasAnswered = false;

  /// What the user is reading.
  AffordAnswer? _shown;

  String? get _note => _name.trim().isEmpty ? null : _name.trim();

  Envelope? _envelopeIn(BudgetSnapshot s) =>
      s.envelopes.where((e) => e.id == _envelopeId).firstOrNull;

  Project? _projectIn(BudgetSnapshot s, Day today) =>
      openProjects(s, today).where((p) => p.id == _projectId).firstOrNull ??
      followedProject(s, today);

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
    final project = _projectIn(s, today);
    final answer = affordAnswerOf(s, envelope, _price, today, project: project);
    if (!answer.canBuy || !answer.sameAs(_shown!)) {
      setState(() => _hasChanged = true);
      return;
    }
    final postponed = widget.postponed;
    final movements = buy(
      plan: answer.plan,
      envelope: envelope,
      project: project,
      on: today,
      note: _note,
      newId: ref.read(newIdProvider),
    );
    final saved = await trySaving(
      context,
      () => repository.recordPurchase(movements, postponedId: postponed?.id),
    );
    if (!saved) return;
    Touch.saved();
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
    final envelope = _envelopeIn(s);
    final project = _projectIn(s, today);
    final answer = _shown = envelope == null || _price == 0
        ? null
        : affordAnswerOf(s, envelope, _price, today, project: project);
    final helpers = answer == null
        ? const <Project>[]
        : projectsToAsk(s, answer.plan, today);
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

    final isFirst = answer != null && !_hasAnswered;
    if (isFirst) _hasAnswered = true;

    final margin = pageMargin(context);
    Widget inset(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: margin),
      child: child,
    );
    final choices = [
      for (final e in envelopesByUse(s, today))
        Choice(
          e.name,
          art: artOf(e.name),
          isSelected: e.id == _envelopeId,
          onTap: () {
            // The answer shows where the keyboard was.
            FocusManager.instance.primaryFocus?.unfocus();
            setState(() {
              _envelopeId = e.id;
              _hasChanged = false;
            });
          },
        ),
    ];

    return MilegoPage(
      title: "Je peux me l'offrir ?",
      margin: 0,
      bottom: BottomAction(
        label: "Enregistrer l'achat",
        onPressed: (answer?.canBuy ?? false) && !_saving ? _buy : null,
        secondaryLabel: 'Y repenser',
        onSecondary: answer != null && !_saving
            ? () => _postpone(envelope!)
            : null,
      ),
      children: [
        inset(
          AmountField(
            label: 'Prix',
            large: true,
            initial: _price,
            autofocus: widget.postponed == null,
            onChanged: (v) => setState(() {
              _price = v;
              _hasChanged = false;
            }),
          ),
        ),
        const SizedBox(height: 4),
        inset(
          TextFormField(
            initialValue: _name,
            maxLength: 40,
            buildCounter: quietCounter,
            style: context.text.bodyLarge,
            textCapitalization: TextCapitalization.sentences,
            decoration: lineDecoration(context, 'Quoi ? (facultatif)'),
            onChanged: (v) => _name = v,
          ),
        ),
        const SizedBox(height: 20),
        inset(Text('Dans quelle enveloppe ?', style: context.text.labelLarge)),
        const SizedBox(height: 8),
        if (isLargeText(context))
          inset(Wrap(spacing: 8, runSpacing: 8, children: choices))
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: margin),
            child: Row(spacing: 8, children: choices),
          ),
        if (answer != null) ...[
          const SizedBox(height: 18),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: margin - 8),
            child: AnswerPanel(
              answer,
              envelope: envelope!,
              project: projectViewOf(s, today, project)?.card,
              today: today,
              hasChanged: _hasChanged,
              arrives: isFirst,
            ),
          ),
          if (helpers.length > 1) ...[
            const SizedBox(height: 18),
            inset(
              Text('Quel projet complète ?', style: context.text.labelLarge),
            ),
            const SizedBox(height: 8),
            inset(
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in helpers)
                    Choice(
                      p.name,
                      isSelected: p.id == project?.id,
                      onTap: () => setState(() {
                        _projectId = p.id;
                        _hasChanged = false;
                      }),
                    ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}
