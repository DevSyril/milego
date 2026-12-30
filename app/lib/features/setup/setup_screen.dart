import 'package:budget_engine/budget_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/bottom_action.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/money.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../backup/import_screen.dart';
import 'project_fields.dart';
import 'setup_plan.dart';

/// Four short steps to a first budget.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  static const _steps = 4;

  int _step = 0;
  int _available = 0;
  final _templates = [...envelopeTemplates];

  /// Monthly amount of each chosen envelope, 0 when not decided.
  final _monthly = <EnvelopeTemplate, int>{};
  var _project = const ProjectDraft();
  SetupPlan? _plan;
  bool _saving = false;

  void _next({bool withProject = true}) => setState(() {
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
    try {
      // Replaced by the home screen as soon as the budget exists.
      await trySaving(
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
      0 => ("Combien d'argent as-tu aujourd'hui ?", _availableStep()),
      1 => ('Où va ton argent ?', _envelopesStep()),
      2 => ('Tu économises pour quoi ?', _projectStep()),
      _ => ('Voici ta répartition', _reviewStep()),
    };
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: _step == 0
              ? null
              : BackButton(onPressed: () => setState(() => _step--)),
          title: Semantics(
            label: 'Étape ${_step + 1} sur $_steps',
            child: LinearProgressIndicator(value: (_step + 1) / _steps),
          ),
        ),
        body: SingleChildScrollView(
          key: ValueKey(_step),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              ...body,
            ],
          ),
        ),
        bottomNavigationBar: switch (_step) {
          0 => BottomAction(
            label: 'Continuer',
            onPressed: _next,
            secondaryLabel: "J'ai déjà une sauvegarde",
            onSecondary: () => openScreen(context, const ImportScreen()),
          ),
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
            onPressed: _saving ? null : _start,
          ),
        },
      ),
    );
  }

  List<Widget> _availableStep() => [
    const Text('Compte tout : espèces, mobile money, banque.'),
    const SizedBox(height: 20),
    AmountField(
      label: 'Argent disponible',
      initial: _available,
      onChanged: (v) => _available = v,
    ),
  ];

  List<Widget> _envelopesStep() => [
    const Text(
      'Choisis tes enveloppes. Tu peux les changer à tout moment, et laisser '
      'le montant vide si tu ne sais pas encore.',
    ),
    const SizedBox(height: 8),
    for (final t in _templates) ...[
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(t.name),
        value: _monthly.containsKey(t),
        onChanged: (checked) =>
            setState(() => checked! ? _monthly[t] = 0 : _monthly.remove(t)),
      ),
      if (_monthly.containsKey(t))
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 12),
          child: AmountField(
            key: ValueKey(t),
            label: '${t.name}, par mois (facultatif)',
            initial: _monthly[t]!,
            onChanged: (v) => _monthly[t] = v,
          ),
        ),
    ],
    Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: _addEnvelope,
        icon: const Icon(Icons.add),
        label: const Text('Autre enveloppe'),
      ),
    ),
  ];

  List<Widget> _projectStep() => [
    const Text(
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
    return [
      Text(
        plan.available == 0
            ? "Rien à répartir pour l'instant. Ajoute ton prochain revenu "
                  'depuis l\'accueil.'
            : 'Chaque franc a une place. Rien ne sort de ta poche : '
                  "c'est toi qui décides.",
      ),
      const SizedBox(height: 12),
      for (final e in plan.envelopes)
        _ShareLine(e.name, plan.amounts[e.pocket] ?? 0, e.funding),
      if (project != null)
        _ShareLine(
          project.name,
          plan.amounts[project.pocket] ?? 0,
          project.funding,
        ),
      const Divider(height: 24),
      _ShareLine('À répartir', plan.unallocated, const NoFunding()),
      const Text(
        "À répartir : l'argent dont tu n'as pas encore décidé l'usage.",
      ),
    ];
  }
}

class _ShareLine extends StatelessWidget {
  const _ShareLine(this.name, this.amount, this.funding);

  final String name;
  final int amount;
  final Funding funding;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final wanted = switch (funding) {
      FixedFunding(:final amount) => amount,
      _ => 0,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            children: [
              Text(name, style: text.bodyLarge),
              Text(formatFrancs(amount), style: text.titleMedium),
            ],
          ),
          if (amount < wanted)
            Text(
              'Prévu : ${formatFrancs(wanted)}. Le reste viendra avec ton '
              'prochain revenu.',
              style: text.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  String _name = '';

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Nouvelle enveloppe'),
    content: TextField(
      autofocus: true,
      maxLength: 40,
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
