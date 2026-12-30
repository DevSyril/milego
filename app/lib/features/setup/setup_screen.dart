import 'package:budget_engine/budget_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/art.dart';
import '../../core/bottom_action.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_dialog.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/pocket_icon.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../opening/curtain.dart';
import 'project_fields.dart';
import 'setup_plan.dart';

/// Four short steps to a first budget.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({
    required this.isActive,
    required this.firstField,
    required this.onBack,
    super.key,
  });

  /// False while the welcome is shown.
  final bool isActive;

  /// Takes the keyboard once the screen is there.
  final FocusNode firstField;

  /// From the first step.
  final VoidCallback onBack;

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  static const _steps = 4;

  final _hides = ValueNotifier(false);
  final _startKey = GlobalKey();
  int _step = 0;
  bool _isGoingBack = false;
  int _available = 0;
  final _templates = [...envelopeTemplates];

  /// Monthly amount of each chosen envelope, 0 when not decided.
  final _monthly = <EnvelopeTemplate, int>{};
  var _project = const ProjectDraft();
  SetupPlan? _plan;
  bool _saving = false;

  @override
  void dispose() {
    _hides.dispose();
    super.dispose();
  }

  void _back() {
    if (_step == 0) return widget.onBack();
    setState(() {
      _isGoingBack = true;
      _step--;
    });
  }

  void _next({bool withProject = true}) => setState(() {
    _isGoingBack = false;
    if (_step == 2) {
      _plan = SetupPlan.build(
        available: _available,
        monthly: _monthly,
        project: withProject ? _project : null,
        today: ref.read(todayProvider),
        newId: ref.read(newIdProvider),
      );
    }
    _step++;
  });

  Future<void> _start() async {
    if (_saving) return;
    setState(() => _saving = true);
    final plan = _plan!;
    final curtain = Curtain.maybeOf(context);
    var hasStarted = false;
    try {
      Touch.reached();
      await curtain?.cover(_startKey.currentContext!);
      if (!mounted) return;
      // Replaced by the home screen as soon as the budget exists.
      hasStarted = await trySaving(
        context,
        () => ref
            .read(repositoryProvider)
            .startBudget(
              movements: openBudget(
                available: plan.available,
                amounts: plan.amounts,
                on: ref.read(todayProvider),
                newId: ref.read(newIdProvider),
              ),
              envelopes: plan.envelopes,
              project: plan.project,
            ),
      );
    } finally {
      // Nothing else would: the setup is still there.
      if (!hasStarted) curtain?.uncover();
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addEnvelope() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(),
    );
    if (name == null || !mounted) return;
    setState(() {
      final known = _templates
          .where((t) => t.name.toLowerCase() == name.toLowerCase())
          .firstOrNull;
      final template = known ?? EnvelopeTemplate(name);
      if (known == null) _templates.add(template);
      _monthly.putIfAbsent(template, () => 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final (title, body) = switch (_step) {
      // The invisible character keeps « as-tu » on one line.
      0 => ("Combien d'argent as-\u2060tu aujourd'hui ?", _availableStep()),
      1 => ('Où va ton argent ?', _envelopesStep()),
      2 => ('Tu économises pour quoi ?', _projectStep()),
      _ => ('Voici ta répartition', _reviewStep()),
    };
    final isGoingBack = _isGoingBack;
    final duration = Motion.of(context, Motion.medium);
    return PopScope(
      canPop: !widget.isActive,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: HidesContent(
        notifier: _hides,
        child: Scaffold(
          appBar: AppBar(
            leadingWidth: 68,
            leading: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: BackButton(
                style: IconButton.styleFrom(
                  backgroundColor: context.colors.surface,
                  fixedSize: const Size.square(48),
                  shape: const CircleBorder(),
                ),
                onPressed: _back,
              ),
            ),
            titleSpacing: 14,
            title: Padding(
              padding: EdgeInsetsDirectional.only(end: pageMargin(context)),
              child: Semantics(
                label: 'Étape ${_step + 1} sur $_steps',
                child: _Segments(_step + 1, of: _steps),
              ),
            ),
          ),
          body: HidesContentListener(
            notifier: _hides,
            child: AnimatedSwitcher(
              duration: duration,
              switchInCurve: Motion.arrive,
              switchOutCurve: Motion.leave,
              transitionBuilder: (child, animation) {
                final arrives = child.key == ValueKey(_step);
                return _StepMove(
                  animation,
                  from: arrives == isGoingBack ? -24 : 24,
                  child: child,
                );
              },
              child: SingleChildScrollView(
                key: ValueKey(_step),
                padding: EdgeInsets.fromLTRB(
                  pageMargin(context),
                  12,
                  pageMargin(context),
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PageTitle(title),
                    const SizedBox(height: 8),
                    ...body,
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: switch (_step) {
            0 => BottomAction(label: 'Continuer', onPressed: _next),
            1 => BottomAction(
              label: 'Continuer',
              onPressed: _monthly.isEmpty ? null : _next,
            ),
            2 => BottomAction(
              label: 'Continuer',
              onPressed: _project.isComplete ? _next : null,
              secondaryLabel: 'Plus tard',
              onSecondary: () => _next(withProject: false),
            ),
            _ => BottomAction(
              label: 'Commencer',
              buttonKey: _startKey,
              onPressed: _saving ? null : _start,
            ),
          },
        ),
      ),
    );
  }

  Widget _explanation(String text) => Text(
    text,
    style: context.text.bodyLarge!.copyWith(color: context.colors.softInk),
  );

  List<Widget> _availableStep() => [
    _explanation('Compte tout : espèces, mobile money, banque.'),
    const SizedBox(height: 28),
    AmountField(
      label: 'Argent disponible',
      large: true,
      focusNode: widget.firstField,
      initial: _available,
      onChanged: (v) => _available = v,
    ),
  ];

  List<Widget> _envelopesStep() => [
    _explanation(
      'Choisis tes enveloppes. Tu peux les changer à tout moment, et laisser '
      'le montant vide si tu ne sais pas encore.',
    ),
    const SizedBox(height: 20),
    for (final t in _templates)
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _TemplateCard(
          t,
          monthly: _monthly[t],
          onChosen: (isChosen) {
            Touch.select();
            setState(() => isChosen ? _monthly[t] = 0 : _monthly.remove(t));
          },
          onChanged: (v) => _monthly[t] = v,
        ),
      ),
    Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: _addEnvelope,
        icon: const Icon(MilegoIcons.plus, size: 20),
        label: const Text('Autre enveloppe'),
      ),
    ),
  ];

  List<Widget> _projectStep() => [
    _explanation(
      "L'appli te dira quand tu y arrives, et ce que chaque dépense y change.",
    ),
    const SizedBox(height: 20),
    ProjectFields(
      draft: _project,
      onChanged: (v) => setState(() => _project = v),
    ),
  ];

  List<Widget> _reviewStep() {
    final plan = _plan!;
    final project = plan.project;
    final shares = [
      for (final e in plan.envelopes)
        _share(
          PocketIcon(e.pocket, name: e.name),
          e.name,
          plan.amounts[e.pocket] ?? 0,
          e.funding,
        ),
      if (project != null)
        _share(
          const ClaspDot(),
          project.name,
          plan.amounts[project.pocket] ?? 0,
          project.funding,
        ),
    ];
    final c = context.colors;
    return [
      _explanation(
        plan.available == 0
            ? "Rien à répartir pour l'instant. Ajoute ton prochain revenu "
                  'depuis l\'accueil.'
            : 'Chaque franc a une place. Rien ne sort de ta poche : '
                  "c'est toi qui décides.",
      ),
      const SizedBox(height: 20),
      ListCard(
        children: [
          for (final (i, share) in shares.indexed) _Landing(i, child: share),
        ],
      ),
      const SizedBox(height: 12),
      _Landing(
        shares.length,
        child: Panel(
          color: c.mint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 16,
                children: [
                  Text(
                    'À répartir',
                    style: context.text.titleMedium!.copyWith(color: c.tintInk),
                  ),
                  Text(
                    formatFrancs(plan.unallocated),
                    style: context.text.titleMedium!.copyWith(color: c.tintInk),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                "À répartir : l'argent dont tu n'as pas encore décidé "
                "l'usage.",
                style: context.text.bodyMedium!.copyWith(color: c.softTintInk),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _share(Widget icon, String name, int amount, Funding? funding) {
    final wanted = switch (funding) {
      FixedFunding(:final amount) => amount,
      _ => 0,
    };
    return ListRow(
      leading: icon,
      title: Text(name),
      value: Text(formatFrancs(amount)),
      subtitle: amount < wanted
          ? Text(
              'Prévu : ${formatFrancs(wanted)}. Le reste viendra avec ton '
              'prochain revenu.',
            )
          : null,
    );
  }
}

/// How far the setup is.
class _Segments extends StatelessWidget {
  const _Segments(this.done, {required this.of});

  final int done;
  final int of;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      spacing: 6,
      children: [
        for (var i = 0; i < of; i++)
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: ColoredBox(
                color: c.sunken,
                child: SizedBox(
                  height: 6,
                  child: AnimatedFractionallySizedBox(
                    duration: Motion.of(context, Motion.long),
                    curve: Motion.become,
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: i < done ? 1 : 0,
                    child: ColoredBox(color: c.action),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StepMove extends StatelessWidget {
  const _StepMove(this.animation, {required this.from, required this.child});

  final Animation<double> animation;
  final double from;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: animation,
    child: AnimatedBuilder(
      animation: animation,
      builder: (_, child) => Transform.translate(
        offset: Offset(from * (1 - animation.value), 0),
        child: child,
      ),
      child: child,
    ),
  );
}

/// A line that settles just after the one above it.
class _Landing extends StatelessWidget {
  const _Landing(this.index, {required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (Motion.isReduced(context)) return child;
    final delay = 40 * index.clamp(0, 8);
    final total = delay + Motion.medium.inMilliseconds;
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Motion.arrive),
      builder: (_, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// An envelope to choose. Once chosen, it opens on its amount.
class _TemplateCard extends StatelessWidget {
  const _TemplateCard(
    this.template, {
    required this.monthly,
    required this.onChosen,
    required this.onChanged,
  });

  final EnvelopeTemplate template;

  /// Null when it is not chosen.
  final int? monthly;
  final ValueChanged<bool> onChosen;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    borderRadius: BorderRadius.circular(Radii.card),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 4,
          ),
          controlAffinity: ListTileControlAffinity.trailing,
          checkboxScaleFactor: checkboxScale,
          // A long name needs all the room there is.
          secondary: isLargeText(context)
              ? null
              : ArtImage(artOf(template.name), size: 46),
          title: Text(template.name, style: context.text.labelLarge),
          value: monthly != null,
          onChanged: (isChosen) => onChosen(isChosen!),
        ),
        Unfold(
          child: switch (monthly) {
            null => const SizedBox(width: double.infinity),
            final monthly => Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: AmountField(
                label: '${template.name}, par mois (facultatif)',
                initial: monthly,
                isInset: true,
                onChanged: onChanged,
              ),
            ),
          },
        ),
      ],
    ),
  );
}

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  String _name = '';

  @override
  Widget build(BuildContext context) => MilegoDialog(
    title: 'Nouvelle enveloppe',
    content: TextField(
      autofocus: true,
      maxLength: 40,
      buildCounter: quietCounter,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(labelText: 'Nom'),
      onChanged: (v) => setState(() => _name = v.trim()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: _name.isEmpty ? null : () => Navigator.pop(context, _name),
        child: const Text('Ajouter'),
      ),
    ],
  );
}
