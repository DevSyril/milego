import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/theme.dart';
import 'setup_plan.dart';

/// Name, target and planned contribution of a project.
class ProjectFields extends StatelessWidget {
  const ProjectFields({
    required this.draft,
    required this.onChanged,
    super.key,
  });

  final ProjectDraft draft;
  final ValueChanged<ProjectDraft> onChanged;

  @override
  Widget build(BuildContext context) => Column(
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
        onChanged: (v) => onChanged(
          ProjectDraft(name: v, target: draft.target, monthly: draft.monthly),
        ),
      ),
      const SizedBox(height: 12),
      AmountField(
        label: 'Montant à réunir',
        initial: draft.target,
        onChanged: (v) => onChanged(
          ProjectDraft(name: draft.name, target: v, monthly: draft.monthly),
        ),
      ),
      const SizedBox(height: 12),
      AmountField(
        label: 'Cotisation par mois',
        initial: draft.monthly,
        onChanged: (v) => onChanged(
          ProjectDraft(name: draft.name, target: draft.target, monthly: v),
        ),
      ),
    ],
  );
}
