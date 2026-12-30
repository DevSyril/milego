import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/bottom_action.dart';
import '../../core/choice.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';

/// What is still free out of 100 %, without counting [except].
int percentLeft(BudgetSnapshot s, {String? except}) {
  int share(Funding f) => f is PercentFunding ? f.percent : 0;
  final used = s.envelopes
      .where((e) => e.id != except)
      .fold(0, (sum, e) => sum + share(e.funding));
  return s.activeProjects.fold(
    100 - used,
    (left, p) => left - share(p.funding),
  );
}

/// Creates an envelope, or changes [editing].
class EnvelopeForm extends ConsumerStatefulWidget implements Rises {
  const EnvelopeForm({this.editing, super.key});

  final Envelope? editing;

  @override
  ConsumerState<EnvelopeForm> createState() => _EnvelopeFormState();
}

class _EnvelopeFormState extends ConsumerState<EnvelopeForm> {
  late String _name = widget.editing?.name ?? '';
  late EnvelopeType _type = widget.editing?.type ?? EnvelopeType.daily;
  late EnvelopePeriod _period = widget.editing?.period ?? EnvelopePeriod.month;
  late bool _essential = widget.editing?.essential ?? false;
  late Leftover _leftover = widget.editing?.leftover ?? Leftover.carryOver;
  late bool _usesPercent = widget.editing?.funding is PercentFunding;
  late int _amount = switch (widget.editing?.funding) {
    FixedFunding(:final amount) => amount,
    _ => 0,
  };
  late int _percent = switch (widget.editing?.funding) {
    PercentFunding(:final percent) => percent,
    _ => 0,
  };
  bool _showOptions = false;
  bool _saving = false;

  Future<void> _save(BudgetSnapshot s) async {
    if (_saving) return;
    setState(() => _saving = true);
    final editing = widget.editing;
    final positions = s.envelopes.map((e) => e.position);
    try {
      final saved = await trySaving(
        context,
        () => ref
            .read(repositoryProvider)
            .saveEnvelope(
              Envelope(
                id: editing?.id ?? ref.read(newIdProvider)(),
                name: _name.trim(),
                position:
                    editing?.position ??
                    positions.fold(-1, (int max, p) => p > max ? p : max) + 1,
                createdOn: editing?.createdOn ?? ref.read(todayProvider),
                essential: _essential,
                type: _type,
                // A single payment has no weekly pace.
                period: _type == EnvelopeType.singlePayment
                    ? EnvelopePeriod.month
                    : _period,
                leftover: _leftover,
                funding: _usesPercent
                    ? PercentFunding(_percent)
                    : _amount > 0
                    ? FixedFunding(_amount)
                    : null,
              ),
            ),
      );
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

  bool get _isWeekly =>
      _type == EnvelopeType.daily && _period == EnvelopePeriod.week;

  /// An amount per month means nothing per week: it has to be typed again.
  void _change(VoidCallback change) {
    final wasWeekly = _isWeekly;
    change();
    if (_isWeekly != wasWeekly) _amount = 0;
  }

  Widget _choices<T>(
    Map<T, String> labels,
    T value,
    ValueChanged<T> onChanged,
  ) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final MapEntry(key: v, value: label) in labels.entries)
        Choice(
          label,
          isSelected: v == value,
          onTap: () => setState(() => onChanged(v)),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final left = percentLeft(s, except: widget.editing?.id);
    final percentIsValid = _percent >= 1 && _percent <= left;
    final weekly = _isWeekly;
    final canSave =
        _name.trim().isNotEmpty &&
        (!_usesPercent || percentIsValid) &&
        !_saving;
    const gap = SizedBox(height: 24);

    return MilegoPage(
      title: widget.editing == null
          ? 'Nouvelle enveloppe'
          : "Modifier l'enveloppe",
      isClosing: true,
      bottom: BottomAction(
        label: 'Enregistrer',
        onPressed: canSave ? () => _save(s) : null,
      ),
      children: [
        TextFormField(
          initialValue: _name,
          maxLength: 40,
          buildCounter: quietCounter,
          style: context.text.titleMedium,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Nom'),
          onChanged: (v) => setState(() => _name = v),
        ),
        const SizedBox(height: 20),
        _Question('Usage'),
        _choices(
          const {
            EnvelopeType.daily: 'Au fil des jours',
            EnvelopeType.singlePayment: 'Paiement unique',
          },
          _type,
          (v) => _change(() => _type = v),
        ),
        gap,
        if (!_usesPercent)
          AmountField(
            key: ValueKey(weekly),
            label: weekly ? 'Montant par semaine' : 'Montant par mois',
            initial: _amount,
            onChanged: (v) => _amount = v,
          )
        else
          TextFormField(
            key: const ValueKey('percent'),
            initialValue: _percent == 0 ? '' : '$_percent',
            style: context.text.titleMedium,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            decoration: InputDecoration(
              labelText: 'Pourcentage',
              suffixText: '%',
              error: fieldError(
                _percent > left ? 'Il reste $left % à attribuer' : null,
              ),
            ),
            onChanged: (v) => setState(() => _percent = int.tryParse(v) ?? 0),
          ),
        const SizedBox(height: 12),
        Unfold(
          child: _showOptions
              ? _options(s)
              : Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _showOptions = true),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(MilegoIcons.chevronDown, size: 18),
                    label: const Text("Plus d'options"),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _options(BudgetSnapshot s) {
    const gap = SizedBox(height: 24);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(Radii.card),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 4,
                ),
                title: const Text('En pourcentage du revenu'),
                subtitle: const Text('Après les réserves et montants fixes'),
                value: _usesPercent,
                onChanged: (v) => setState(() => _usesPercent = v),
              ),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 4,
                ),
                title: const Text('Essentielle'),
                subtitle: const Text(
                  'Servie en premier, jamais proposée à la baisse',
                ),
                value: _essential,
                onChanged: (v) => setState(() => _essential = v),
              ),
            ],
          ),
        ),
        if (_type == EnvelopeType.daily) ...[
          gap,
          _Question('Période'),
          _choices(
            const {
              EnvelopePeriod.month: 'Par mois',
              EnvelopePeriod.week: 'Par semaine',
            },
            _period,
            (v) => _change(() => _period = v),
          ),
        ],
        gap,
        _Question('En fin de période, ce qui reste'),
        _choices(
          {
            Leftover.carryOver: "Reste dans l'enveloppe",
            Leftover.toProject: s.activeProjects.length > 1
                ? 'Va au projet principal'
                : 'Va au projet',
            Leftover.toUnallocated: 'Revient à répartir',
          },
          _leftover,
          (v) => _leftover = v,
        ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: context.text.titleMedium),
  );
}
