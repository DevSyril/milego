import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/choice.dart';
import '../../core/dock.dart';
import '../../core/layout.dart';
import '../../core/masking.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/navigation.dart';
import '../../core/progress_line.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import '../history/history_screen.dart';
import 'report_view.dart';
import 'share_colors.dart';
import 'share_ring.dart';
import 'spending_bars.dart';

/// Where the money goes and where it comes from.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  Span _span = Span.month;

  /// A day of the period on screen. Null for today, even after midnight.
  Day? _day;

  void _go(Day day, Day today) =>
      setState(() => _day = day >= today ? null : day);

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final report = reportOf(s, _span, _day ?? today, today: today);
    final Report(:period, :shares, :sources) = report;
    final margin = pageMargin(context);
    final text = context.text;
    final soft = text.bodyLarge!.copyWith(color: context.colors.softInk);

    return PlainBars(
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: AmountMask(
            isOn: s.settings.hidesAmounts,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                margin,
                16,
                margin,
                DockScope.clearanceOf(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PageTitle('Bilan'),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (span, label) in const [
                        (Span.week, 'Semaine'),
                        (Span.month, 'Mois'),
                        (Span.year, 'Année'),
                      ])
                        Choice(
                          label,
                          isSelected: span == _span,
                          onTap: () => setState(() => _span = span),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      RoundIconButton(
                        icon: MilegoIcons.chevronRight,
                        isFlipped: true,
                        tooltip: 'Période précédente',
                        onPressed: report.hasBefore
                            ? () => _go(period.start.addDays(-1), today)
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            report.title,
                            style: text.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RoundIconButton(
                        icon: MilegoIcons.chevronRight,
                        tooltip: 'Période suivante',
                        onPressed: report.hasAfter
                            ? () => _go(period.end.addDays(1), today)
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (shares.isEmpty)
                    Panel(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Aucune dépense notée sur cette période.',
                        style: soft,
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    _Spending(report, key: ValueKey((_span, period))),
                  const SectionTitle('Ce qui te rapporte'),
                  if (sources.isEmpty)
                    Panel(
                      child: Text(
                        'Aucun revenu noté sur cette période.',
                        style: soft,
                      ),
                    )
                  else
                    ListCard(
                      children: [
                        for (final source in sources)
                          ListRow(
                            title: Text(source.name),
                            value: AmountText(formatFrancs(source.amount)),
                            subtitle: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: ProgressLine(
                                source.amount / sources.first.amount,
                              ),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 28),
                  ListCard(
                    children: [
                      ListRow.action(
                        icon: MilegoIcons.receiptText,
                        label: 'Tous les mouvements',
                        onTap: () => openScreen(context, const HistoryScreen()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ring, its rows and the bars.
class _Spending extends StatefulWidget {
  const _Spending(this.report, {super.key});

  final Report report;

  @override
  State<_Spending> createState() => _SpendingState();
}

class _SpendingState extends State<_Spending> {
  static const _most = 5;

  bool _isUnfolded = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final Report(:spent, :received, :shares, :period) = widget.report;
    // "Autres" never stands for a single one.
    final isFolded = shares.length > _most + 1;
    final main = isFolded ? shares.sublist(0, _most) : shares;
    final others = isFolded ? shares.sublist(_most) : const <Share>[];
    final othersAmount = others.fold(0, (sum, s) => sum + s.amount);
    final colors = colorsOf(main, c);

    Widget row(Share share, Color color) {
      final pocket = share.pocket;
      return ListRow(
        leading: isLargeText(context)
            ? null
            : ShareGauge(
                share.amount / spent,
                color: color,
                art: artOfShare(share),
              ),
        title: Text(share.name),
        value: AmountText(formatFrancs(share.amount)),
        subtitle: Text(_percent(share.amount, spent)),
        trailing: pocket == null ? null : const RowArrow(),
        onTap: pocket == null
            ? null
            : () => openScreen(context, HistoryScreen.of(pocket, period)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          radius: Radii.panel,
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
          child: Column(
            children: [
              ShareRing(
                [
                  for (final s in main)
                    RingPart(s.amount, colors[s.pocket]!, artOfShare(s)),
                  if (isFolded) RingPart(othersAmount, c.softInk),
                ],
                child: MergeSemantics(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AmountText(
                          formatFrancs(spent),
                          style: text.headlineMedium,
                        ),
                        Text(
                          'dépensés',
                          style: text.bodyMedium!.copyWith(color: c.softInk),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AmountText(
                '${formatFrancs(received)} reçus',
                style: text.titleSmall,
              ),
              if (widget.report.comparison case final comparison?) ...[
                const SizedBox(height: 4),
                _Centered(comparison, c.softInk),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ListCard(
          children: [
            for (final s in main) row(s, colors[s.pocket]!),
            if (isFolded)
              ListRow(
                leading: isLargeText(context)
                    ? null
                    : ShareGauge(othersAmount / spent, color: c.softInk),
                title: Text('Autres (${others.length})'),
                value: AmountText(formatFrancs(othersAmount)),
                subtitle: Text(_percent(othersAmount, spent)),
                trailing: Icon(
                  _isUnfolded ? MilegoIcons.minus : MilegoIcons.chevronDown,
                  size: 20,
                  color: c.softInk,
                ),
                onTap: () => setState(() => _isUnfolded = !_isUnfolded),
              ),
            if (_isUnfolded)
              for (final s in others) row(s, c.softInk),
          ],
        ),
        const SectionTitle('Dépenses dans le temps'),
        SpendingBars(widget.report.bars),
      ],
    );
  }

  static String _percent(int amount, int total) {
    final percent = percentOf(amount, total);
    return percent == 0 ? 'moins de 1 %' : '$percent %';
  }
}

class _Centered extends StatelessWidget {
  const _Centered(this.words, this.color);

  final String words;
  final Color color;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    textAlign: TextAlign.center,
    child: AmountText(
      words,
      style: context.text.bodyMedium!.copyWith(color: color),
    ),
  );
}
