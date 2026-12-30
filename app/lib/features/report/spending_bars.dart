import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/layout.dart';
import '../../core/masking.dart';
import '../../core/milego_colors.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import 'report_view.dart';

/// What was spent along the period. One bar is always chosen, the highest at
/// first: a finger anywhere above another one chooses it.
class SpendingBars extends StatefulWidget {
  const SpendingBars(this.bars, {super.key});

  final List<Bar> bars;

  @override
  State<SpendingBars> createState() => _SpendingBarsState();
}

class _SpendingBarsState extends State<SpendingBars> {
  int? _chosen;

  int get _most => widget.bars.fold(0, (most, b) => max(most, b.amount));

  int get _shown => _chosen ?? widget.bars.indexWhere((b) => b.amount == _most);

  void _choose(int i) {
    if (i < 0 || i >= widget.bars.length || i == _shown) return;
    Touch.select();
    setState(() => _chosen = i);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final bars = widget.bars;
    final shown = _shown;
    final bar = bars[shown];
    final name = bar.name[0].toUpperCase() + bar.name.substring(1);
    String spoken(int i) => AmountMask.isOnIn(context)
        ? '${bars[i].name} : montant masqué'
        : '${bars[i].name} : ${formatFrancs(bars[i].amount)}';

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text(name, style: text.bodyMedium!.copyWith(color: c.softInk)),
                AmountText(formatFrancs(bar.amount), style: text.titleMedium),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            slider: true,
            label: 'Graphique des dépenses',
            value: spoken(shown),
            increasedValue: shown + 1 < bars.length ? spoken(shown + 1) : null,
            decreasedValue: shown > 0 ? spoken(shown - 1) : null,
            onIncrease: shown + 1 < bars.length
                ? () => _choose(shown + 1)
                : null,
            onDecrease: shown > 0 ? () => _choose(shown - 1) : null,
            excludeSemantics: true,
            child: LayoutBuilder(
              builder: (_, box) {
                void at(Offset p) =>
                    _choose((p.dx / box.maxWidth * bars.length).floor());
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => at(d.localPosition),
                  onHorizontalDragUpdate: (d) => at(d.localPosition),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (i, b) in bars.indexed)
                        Expanded(
                          child: _BarColumn(
                            b,
                            share: _most == 0 ? 0 : b.amount / _most,
                            isChosen: i == shown,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn(this.bar, {required this.share, required this.isChosen});

  final Bar bar;

  /// Compared with the highest.
  final double share;
  final bool isChosen;

  static const _height = 112.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        SizedBox(
          height: _height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: share),
              duration: Motion.of(context, Motion.open),
              curve: Motion.arrive,
              builder: (_, share, _) => FractionallySizedBox(
                widthFactor: .64,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 28),
                  child: SizedBox(
                    height: share == 0 ? 0 : max(3, share * _height),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: isChosen
                            ? c.action
                            : c.action.withValues(alpha: c.isDark ? .4 : .5),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(5),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        ColoredBox(
          color: c.sunken,
          child: const SizedBox(height: 1.5, width: double.infinity),
        ),
        const SizedBox(height: 6),
        // As wide as its bar, whatever the size of the text.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            bar.label,
            style: context.text.bodySmall!.copyWith(
              color: isChosen ? c.ink : c.softInk,
              fontWeight: isChosen ? FontWeight.w600 : null,
            ),
          ),
        ),
      ],
    );
  }
}
