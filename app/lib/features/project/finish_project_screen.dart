import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/bottom_action.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../../core/saving.dart';
import '../../core/stitch_track.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../core/undo.dart';
import '../../data/providers.dart';
import '../envelopes/move_money_screen.dart';
import 'project_media.dart';

/// Asks what the project really cost, then closes it.
class FinishProjectScreen extends ConsumerStatefulWidget implements Rises {
  const FinishProjectScreen(this.project, {super.key});

  final Project project;

  @override
  ConsumerState<FinishProjectScreen> createState() =>
      _FinishProjectScreenState();
}

class _FinishProjectScreenState extends ConsumerState<FinishProjectScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arrival;

  late int _paid = min(
    widget.project.target,
    max(0, ref.read(snapshotProvider).value?.journal.balance(_pocket) ?? 0),
  );
  bool _saving = false;

  /// Once it is recorded: the clasp reaches the end of the path.
  bool _isDone = false;

  /// What the screen still shows while the clasp moves: the money is gone.
  BudgetSnapshot? _before;

  @override
  void initState() {
    super.initState();
    _arrival = AnimationController(vsync: this, duration: Motion.long);
  }

  @override
  void dispose() {
    _arrival.dispose();
    super.dispose();
  }

  Pocket get _pocket => widget.project.pocket;

  Future<void> _finish(BudgetSnapshot s) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _before = s;
    });
    final p = widget.project;
    final repository = ref.read(repositoryProvider);
    try {
      final movements = finishProject(
        project: p,
        paid: _paid,
        journal: s.journal,
        on: ref.read(todayProvider),
        newId: ref.read(newIdProvider),
      );
      final saved = await trySaving(
        context,
        () => repository.closeProject(
          p.copyWith(status: ProjectStatus.completed),
          movements,
        ),
      );
      if (!mounted) return;
      if (!saved) {
        setState(() {
          _saving = false;
          _before = null;
        });
        return;
      }
      Touch.reached();
      showUndo(
        context,
        '${p.name} : projet terminé. Bravo !',
        () => repository.revert(
          undo: [if (movements.isNotEmpty) movements.first.operationId],
          project: p,
        ),
      );
      if (!Motion.isReduced(context)) {
        setState(() => _isDone = true);
        await _arrival.forward().orCancel;
        if (!mounted) return;
      }
      Navigator.pop(context, true);
    } on TickerCanceled {
      // The user already left.
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _before = null;
        });
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final s = _before ?? now;
    final held = s.journal.balance(_pocket);
    final left = held - _paid;
    return MilegoPage(
      title: 'Terminer ${widget.project.name}',
      isClosing: true,
      bottom: BottomAction(
        label: 'Terminer',
        onPressed: left >= 0 && !_saving ? () => _finish(s) : null,
      ),
      children: [
        Panel(
          color: MilegoColors.palm,
          radius: Radii.panel,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: ExcludeSemantics(
            child: StitchTrack(
              progress: _isDone
                  ? 1
                  : (held / widget.project.target).clamp(0, 1),
              height: 42,
            ),
          ),
        ),
        const SizedBox(height: 24),
        AmountField(
          label: 'Prix payé',
          large: true,
          initial: _paid,
          error: left < 0
              ? 'Il y a ${formatFrancs(held)} dans ${widget.project.name}'
              : null,
          onChanged: (v) => setState(() => _paid = v),
        ),
        if (left < 0 && widget.project.isActive) ...[
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => openScreen(
              context,
              MoveMoneyScreen(to: _pocket, amount: -left),
            ),
            child: const Text(
              'Compléter le projet',
              textAlign: TextAlign.center,
            ),
          ),
        ],
        if (left > 0) ...[
          const SizedBox(height: 16),
          Text(
            '${formatFrancs(left)} reviendront dans À répartir.',
            style: context.text.bodyLarge,
          ),
        ],
        if (s.mediaOf(widget.project.id).isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(mediaErasedText, style: context.text.bodyLarge),
        ],
      ],
    );
  }
}
