import 'package:budget_engine/budget_engine.dart';

final class EnvelopeTemplate {
  const EnvelopeTemplate(
    this.name, {
    this.essential = false,
    this.type = EnvelopeType.daily,
  });

  final String name;
  final bool essential;
  final EnvelopeType type;
}

const envelopeTemplates = [
  EnvelopeTemplate('Alimentation', essential: true),
  EnvelopeTemplate('Transport'),
  EnvelopeTemplate('Loyer', essential: true, type: EnvelopeType.singlePayment),
  EnvelopeTemplate('Santé', essential: true),
  EnvelopeTemplate('Communication'),
  EnvelopeTemplate('Famille'),
  EnvelopeTemplate('Loisirs'),
];

/// What the user typed about a project.
final class ProjectDraft {
  const ProjectDraft({
    this.name = '',
    this.target = 0,
    this.monthly = 0,
    this.deadline,
  });

  final String name;
  final int target;
  final int monthly;
  final Day? deadline;

  /// Enough for a project made before deadlines existed.
  bool get hasTarget => name.trim().isNotEmpty && target > 0;
  bool get isComplete => hasTarget && deadline != null;

  ProjectDraft copyWith({
    String? name,
    int? target,
    int? monthly,
    Day? deadline,
  }) => ProjectDraft(
    name: name ?? this.name,
    target: target ?? this.target,
    monthly: monthly ?? this.monthly,
    deadline: deadline ?? this.deadline,
  );

  Project build({required Day today, required NewId newId}) => Project(
    id: newId(),
    name: name.trim(),
    target: target,
    plannedMonthly: monthly,
    createdOn: today,
    deadline: deadline,
    funding: monthly > 0 ? FixedFunding(monthly) : null,
  );
}

/// The budget ready to be recorded.
final class SetupPlan {
  SetupPlan._(this.available, this.envelopes, this.project, this.amounts);

  factory SetupPlan.build({
    required int available,
    required Map<EnvelopeTemplate, int> monthly,
    ProjectDraft? project,
    required Day today,
    required NewId newId,
  }) {
    // Single payments such as rent come first: they cannot be reduced.
    final ordered = [
      for (final type in [EnvelopeType.singlePayment, EnvelopeType.daily])
        ...monthly.keys.where((t) => t.type == type),
    ];
    final envelopes = [
      for (final (i, t) in ordered.indexed)
        Envelope(
          id: newId(),
          name: t.name,
          position: i,
          createdOn: today,
          essential: t.essential,
          type: t.type,
          funding: monthly[t]! > 0 ? FixedFunding(monthly[t]!) : null,
        ),
    ];
    final built = project?.build(today: today, newId: newId);
    final amounts = available == 0
        ? const <Pocket, int>{}
        : proposeAllocation(
            income: available,
            journal: Journal([]),
            envelopes: envelopes,
            reserves: const [],
            projects: [?built],
            today: today,
            startDay: 1,
          ).amounts;
    return SetupPlan._(available, envelopes, built, amounts);
  }

  final int available;
  final List<Envelope> envelopes;
  final Project? project;
  final Map<Pocket, int> amounts;

  int get unallocated =>
      available - amounts.values.fold(0, (sum, a) => sum + a);
}
