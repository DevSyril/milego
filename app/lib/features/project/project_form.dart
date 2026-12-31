import 'package:budget_engine/budget_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/bottom_action.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../setup/project_fields.dart';
import '../setup/setup_plan.dart';
import 'project_carousel.dart';

const _maxMilestones = 5;
const _maxDescription = 500;

final class _MilestoneDraft {
  _MilestoneDraft([this.name = '', this.amount = 0]);

  final key = UniqueKey();
  String name;
  int amount;

  bool get isBlank => name.trim().isEmpty && amount == 0;
  bool get isComplete => name.trim().isNotEmpty && amount > 0;
}

/// Creates a project, or changes [editing].
class ProjectForm extends ConsumerStatefulWidget implements Rises {
  const ProjectForm({this.editing, this.monthly, super.key});

  /// A contribution to propose instead of the present one.
  final int? monthly;

  final Project? editing;

  @override
  ConsumerState<ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends ConsumerState<ProjectForm> {
  late var _draft = switch (widget.editing) {
    final p? => ProjectDraft(
      name: p.name,
      target: p.target,
      monthly: widget.monthly ?? p.plannedMonthly,
      deadline: p.deadline,
    ),
    null => const ProjectDraft(),
  };
  late final _milestones = [
    for (final m in widget.editing?.milestones ?? const <Milestone>[])
      _MilestoneDraft(m.name, m.amount),
  ];
  late String _description = widget.editing?.description ?? '';
  bool _saving = false;

  Project _build() {
    final milestones = [
      for (final m in _milestones)
        if (m.isComplete) Milestone(m.name.trim(), m.amount),
    ]..sort((a, b) => a.amount.compareTo(b.amount));
    final built = _draft.build(
      today: ref.read(todayProvider),
      newId: ref.read(newIdProvider),
    );
    final editing = widget.editing;
    final description = _description.trim();
    if (editing == null) {
      return built.copyWith(milestones: milestones, description: description);
    }
    return editing.copyWith(
      name: built.name,
      description: description,
      target: built.target,
      deadline: built.deadline,
      plannedMonthly: built.plannedMonthly,
      // A share of the income was not set from this amount.
      funding: editing.funding is PercentFunding ? null : built.funding,
      milestones: milestones,
    );
  }

  String? _errorOf(_MilestoneDraft m) {
    if (m.amount == 0) return null;
    if (_draft.target > 0 && m.amount >= _draft.target) {
      return "Moins que l'objectif : ${formatFrancs(_draft.target)}";
    }
    return _milestones.any((o) => o != m && o.amount == m.amount)
        ? 'Un autre palier a ce montant'
        : null;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final repository = ref.read(repositoryProvider);
    try {
      final project = _build();
      final saved = await trySaving(
        context,
        () => repository.saveProject(project),
      );
      if (!mounted) return;
      if (saved) {
        Touch.saved();
        // The tab shows the project just made.
        ref.read(selectedProjectProvider.notifier).choose(project.id);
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
    final editing = widget.editing;
    final creating = editing == null;
    final isReady = editing != null && editing.deadline == null
        ? _draft.hasTarget
        : _draft.isComplete;
    final milestonesAreValid = _milestones.every(
      (m) => m.isBlank || m.isComplete && _errorOf(m) == null,
    );
    return MilegoPage(
      title: creating ? 'Nouveau projet' : 'Ajuster le projet',
      isClosing: true,
      bottom: BottomAction(
        label: creating ? 'Créer le projet' : 'Enregistrer',
        onPressed: isReady && milestonesAreValid && !_saving ? _save : null,
      ),
      children: [
        ProjectFields(
          draft: _draft,
          editing: editing,
          onChanged: (v) => setState(() => _draft = v),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: _description,
          maxLength: _maxDescription,
          minLines: 2,
          maxLines: 6,
          buildCounter: quietCounter,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Description',
            hintText: 'Pourquoi ce projet compte pour toi, si tu veux.',
          ),
          onChanged: (v) => _description = v,
        ),
        const SizedBox(height: 28),
        Text('Paliers', style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Des étapes sur le chemin, si tu veux.',
          style: context.text.bodyMedium,
        ),
        for (final m in _milestones)
          Padding(
            key: m.key,
            padding: const EdgeInsets.only(top: 12),
            child: Panel(
              padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          initialValue: m.name,
                          maxLength: 40,
                          buildCounter: quietCounter,
                          style: context.text.titleMedium,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: 'Nom du palier',
                            fillColor: context.colors.ground,
                          ),
                          onChanged: (v) => setState(() => m.name = v),
                        ),
                        const SizedBox(height: 8),
                        AmountField(
                          label: 'Montant du palier',
                          initial: m.amount,
                          isInset: true,
                          error: _errorOf(m),
                          onChanged: (v) => setState(() => m.amount = v),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Retirer ce palier',
                    onPressed: () => setState(() => _milestones.remove(m)),
                    icon: const Icon(MilegoIcons.x, size: 20),
                  ),
                ],
              ),
            ),
          ),
        if (_milestones.length < _maxMilestones)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () =>
                  setState(() => _milestones.add(_MilestoneDraft())),
              icon: const Icon(MilegoIcons.plus, size: 20),
              label: const Text('Ajouter un palier'),
            ),
          ),
      ],
    );
  }
}
