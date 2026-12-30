import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/dates.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/of_name.dart';
import '../../core/stitch_track.dart';
import '../../core/theme.dart';
import '../project/project_view.dart';
import 'afford_view.dart';

/// The answer, seen before it is read: its colour, then what it costs.
class AnswerPanel extends StatefulWidget {
  const AnswerPanel(
    this.answer, {
    required this.envelope,
    required this.project,
    required this.today,
    this.hasChanged = false,
    this.arrives = false,
    super.key,
  });

  final AffordAnswer answer;
  final Envelope envelope;
  final ProjectCard? project;
  final Day today;

  /// Whether the budget moved while the user was reading.
  final bool hasChanged;

  /// The first answer comes up; the next ones only change.
  final bool arrives;

  @override
  State<AnswerPanel> createState() => _AnswerPanelState();
}

class _AnswerPanelState extends State<AnswerPanel>
    with SingleTickerProviderStateMixin {
  static const _settle = Duration(milliseconds: 260);
  static final _total = Motion.medium + Motion.long + _settle;

  late final _arrival = AnimationController(vsync: this, duration: _total);

  /// The clasp leaves the old date once the panel is there.
  late final _clasp = CurvedAnimation(
    parent: _arrival,
    curve: Interval(
      _part(Motion.medium),
      _part(Motion.medium + Motion.long),
      curve: Motion.become,
    ),
  );

  static double _part(Duration d) => d.inMicroseconds / _total.inMicroseconds;

  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    if (widget.arrives && !Motion.isReduced(context)) {
      _arrival.forward();
    } else {
      _arrival.value = 1;
    }
  }

  @override
  void didUpdateWidget(AnswerPanel old) {
    super.didUpdateWidget(old);
    // While the user types, everything changes at once.
    if (!old.answer.sameAs(widget.answer)) _arrival.value = 1;
  }

  @override
  void dispose() {
    _clasp.dispose();
    _arrival.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final AnswerPanel(:answer, :envelope, :project, :today) = widget;
    final plan = answer.plan;
    final isYes = plan.verdict == Verdict.yes;
    final arrival = project?.arrival;
    final delay = plan.projectDelayDays ?? 0;
    final ink = c.tintInk;
    final parts = isYes ? const <_Part>[] : _partsOf(answer, envelope, c);

    final content = Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.hasChanged) ...[
            ErrorLine(
              child: Text(
                'Ton budget a changé. Voici la nouvelle réponse :',
                style: TextStyle(color: ink),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: LimitedTextScale(
                  child: Text(
                    answer.title,
                    style: text.headlineSmall!.copyWith(color: ink),
                  ),
                ),
              ),
              if (isYes) ArtImage(artOf(envelope.name), size: 72),
            ],
          ),
          if (isYes)
            for (final line in answer.lines)
              Text(line, style: text.bodyLarge!.copyWith(color: ink)),
          if (plan.verdict == Verdict.delaysProject &&
              arrival != null &&
              delay >= 1) ...[
            const SizedBox(height: 12),
            DelayFrieze(
              before: formatDate(arrival, today: today),
              after: formatDate(arrival.addDays(delay), today: today),
              days: delay,
              clasp: _clasp,
            ),
          ],
          if (parts.isNotEmpty) ...[
            const SizedBox(height: 16),
            ExcludeSemantics(child: _PriceSplit(parts)),
            const SizedBox(height: 10),
            for (final part in parts)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top:
                            (MediaQuery.textScalerOf(context).scale(16) *
                                    text.bodyLarge!.height! -
                                10) /
                            2,
                      ),
                      child: CustomPaint(
                        size: const Size.square(10),
                        painter: _PartPainter(part),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        part.text,
                        style: text.bodyLarge!.copyWith(color: ink),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );

    return AnimatedBuilder(
      animation: _arrival,
      builder: (_, child) => Transform.translate(
        offset: Offset(
          0,
          24 *
              (1 -
                  Interval(
                    0,
                    _part(Motion.medium),
                    curve: Motion.arrive,
                  ).transform(_arrival.value)),
        ),
        child: child,
      ),
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.short),
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
        decoration: BoxDecoration(
          color: switch (plan.verdict) {
            Verdict.yes => c.mint,
            Verdict.yesWithTradeoff => c.lilac,
            Verdict.delaysProject => c.mango,
            Verdict.notNow => c.sunken,
          },
          borderRadius: BorderRadius.circular(Radii.panel),
        ),
        child: content,
      ),
    );
  }
}

/// One of the places the price comes from.
final class _Part {
  const _Part(this.amount, this.color, this.text, {this.isMissing = false});

  final int amount;
  final Color color;
  final String text;

  /// Drawn as an empty outline.
  final bool isMissing;
}

List<_Part> _partsOf(AffordAnswer answer, Envelope e, MilegoColors c) {
  final plan = answer.plan;
  return [
    if (plan.fromEnvelope > 0)
      _Part(
        plan.fromEnvelope,
        c.envelopeShare,
        '${formatFrancs(plan.fromEnvelope)} viennent ${ofName(e.name)}.',
      ),
    if (plan.fromUnallocated > 0)
      _Part(
        plan.fromUnallocated,
        c.tintInk,
        '${formatFrancs(plan.fromUnallocated)} viennent de À répartir.',
      ),
    if (plan.fromProject > 0)
      _Part(
        plan.fromProject,
        c.clasp,
        '${formatFrancs(plan.fromProject)} viennent '
        '${ofName(answer.projectName ?? 'ton projet')}.',
      ),
    if (plan.missing > 0)
      _Part(plan.missing, c.softTintInk, answer.lines.single, isMissing: true),
  ];
}

class _PriceSplit extends StatelessWidget {
  const _PriceSplit(this.parts);

  final List<_Part> parts;

  static const _gap = 4.0;
  static const _least = 8.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final total = parts.fold(0, (sum, p) => sum + p.amount);
      // Each part gets the least it needs, then its share of the rest.
      final rest =
          constraints.maxWidth -
          _gap * (parts.length - 1) -
          _least * parts.length;
      return Row(
        spacing: _gap,
        children: [
          for (final p in parts)
            CustomPaint(
              size: Size(_least + rest * p.amount / total, 12),
              painter: _PartPainter(p),
            ),
        ],
      );
    },
  );
}

class _PartPainter extends CustomPainter {
  _PartPainter(this.part);

  final _Part part;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    final box = Offset.zero & size;
    if (!part.isMissing) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, radius),
        Paint()..color = part.color,
      );
      return;
    }
    canvas.drawPath(
      dashed(
        Path()..addRRect(RRect.fromRectAndRadius(box.deflate(.75), radius)),
        dash: 3,
        gap: 2.5,
      ),
      Paint()
        ..color = part.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_PartPainter old) =>
      old.part.color != part.color || old.part.isMissing != part.isMissing;
}

/// The project before and after. A sketch: its points do not move with the
/// price, or it would shake while the user types.
class DelayFrieze extends StatelessWidget {
  const DelayFrieze({
    required this.before,
    required this.after,
    required this.days,
    required this.clasp,
    super.key,
  });

  final String before;
  final String after;
  final int days;

  /// From the old date, 0, to the new one, 1.
  final Animation<double> clasp;

  static const _arch = 40.0;
  static const _dot = 13.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final small = context.text.bodySmall!;
    final scaler = MediaQuery.textScalerOf(context);
    final strong = small.copyWith(
      color: c.tintInk,
      fontWeight: FontWeight.w600,
    );
    final soft = small.copyWith(color: c.softTintInk);

    double widthOf(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textScaler: scaler,
        textDirection: TextDirection.ltr,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final count = days == 1 ? '1 jour' : '$days jours';
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final x1 = width * .57;
          final x2 = width * .87;
          double leftOf(double centre, double size) =>
              (centre - size / 2).clamp(0, max(0, width - size));

          final today = widthOf("Aujourd'hui", soft);
          final w1 = widthOf(before, soft);
          final w2 = widthOf(after, strong);
          final wCount = widthOf(count, strong);
          final left1 = leftOf(x1, w1);
          final left2 = leftOf(x2, w2);
          final fits =
              today + 12 <= left1 && left1 + w1 + 12 <= left2 && w2 <= width;
          final line = scaler.scale(small.fontSize!) * small.height!;
          final base = line + 4 + _arch;
          final labels = base + _dot + 8;

          Widget at(double left, double top, String text, TextStyle style) =>
              Positioned(
                left: left,
                top: top,
                child: Text(text, style: style, maxLines: 1, softWrap: false),
              );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: labels + line,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _FriezePainter(
                            clasp,
                            x1: x1,
                            x2: x2,
                            base: base,
                            arch: _arch,
                            ink: c.tintInk,
                            soft: c.softTintInk,
                            claspColor: c.clasp,
                          ),
                        ),
                      ),
                    ),
                    at(leftOf((x1 + x2) / 2, wCount), 0, count, strong),
                    at(0, labels, "Aujourd'hui", soft),
                    if (fits) ...[
                      at(left1, labels, before, soft),
                      at(left2, labels, after, strong),
                    ],
                  ],
                ),
              ),
              if (!fits) ...[
                const SizedBox(height: 6),
                Text('Avant : $before', style: soft),
                Text('Après : $after', style: strong),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _FriezePainter extends CustomPainter {
  _FriezePainter(
    this.clasp, {
    required this.x1,
    required this.x2,
    required this.base,
    required this.arch,
    required this.ink,
    required this.soft,
    required this.claspColor,
  }) : super(repaint: clasp);

  final Animation<double> clasp;
  final double x1;
  final double x2;
  final double base;
  final double arch;
  final Color ink;
  final Color soft;
  final Color claspColor;

  @override
  void paint(Canvas canvas, Size size) {
    const x0 = 6.0;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(Offset(x0, base), 5.5, Paint()..color = ink)
      ..drawLine(
        Offset(x0, base),
        Offset(x1 - 13, base),
        line
          ..color = ink
          ..strokeWidth = 4,
      )
      ..drawPath(
        dashed(
          Path()
            ..moveTo(x1 + 15, base)
            ..lineTo(x2 - 17, base),
          dash: .1,
          gap: 8,
        ),
        line
          ..color = soft.withValues(alpha: .6)
          ..strokeWidth = 3.5,
      )
      ..drawPath(
        dashed(
          Path()..addArc(
            Rect.fromLTRB(x1, base - arch, x2, base + arch),
            pi + .28,
            pi - .6,
          ),
          dash: 7,
          gap: 8,
        ),
        line
          ..color = claspColor
          ..strokeWidth = 3.5,
      )
      ..drawCircle(
        Offset(x1, base),
        8,
        line
          ..color = ink
          ..strokeWidth = 4,
      );
    final angle = pi * clasp.value;
    canvas.drawCircle(
      Offset(
        (x1 + x2) / 2 - (x2 - x1) / 2 * cos(angle),
        base - arch * sin(angle),
      ),
      12,
      Paint()..color = claspColor,
    );
  }

  @override
  bool shouldRepaint(_FriezePainter old) =>
      old.x1 != x1 ||
      old.x2 != x2 ||
      old.base != base ||
      old.ink != ink ||
      old.soft != soft ||
      old.claspColor != claspColor;
}
