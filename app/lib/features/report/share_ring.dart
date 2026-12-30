import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/milego_colors.dart';
import '../../core/motion.dart';

final class RingPart {
  const RingPart(this.amount, this.color, [this.art]);

  final int amount;
  final Color color;

  /// Sits on the ring, when there is room: colour never speaks alone.
  final Art? art;
}

/// Who paid what, around [child]. The rows below say the same in words.
class ShareRing extends StatelessWidget {
  const ShareRing(this.parts, {required this.child, super.key});

  final List<RingPart> parts;
  final Widget child;

  static const _size = 244.0;
  static const _width = 26.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _size),
        child: AspectRatio(
          aspectRatio: 1,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Motion.of(context, Motion.open),
            curve: Motion.arrive,
            builder: (_, turn, child) => CustomPaint(
              painter: _RingPainter(
                parts,
                turn: turn,
                empty: c.sunken,
                badge: c.surface,
              ),
              child: child,
            ),
            child: Padding(
              padding: const EdgeInsets.all(_width + 26),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(
    this.parts, {
    required this.turn,
    required this.empty,
    required this.badge,
  }) : super(repaint: ArtStore.instance);

  final List<RingPart> parts;

  /// How much of the ring is there, from 0 to 1.
  final double turn;
  final Color empty;
  final Color badge;

  static const _gap = 3.0;
  static const _badge = 19.0;

  @override
  void paint(Canvas canvas, Size size) {
    const width = ShareRing._width;
    // The badges are a little wider than the ring.
    final radius = size.shortestSide / 2 - _badge;
    final center = size.center(Offset.zero);
    final box = Rect.fromCircle(center: center, radius: radius);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final total = parts.fold(0, (sum, p) => sum + p.amount);
    if (total == 0) {
      canvas.drawCircle(center, radius, pen..color = empty);
      return;
    }
    final gap = parts.length == 1 ? 0.0 : _gap / radius;
    final badges = <(Offset, Art)>[];
    var from = -pi / 2;
    for (final part in parts) {
      final sweep = 2 * pi * turn * part.amount / total;
      // The smallest share still shows.
      final drawn = max(sweep - gap, min(sweep, 1 / radius));
      canvas.drawArc(
        box,
        from + (sweep - drawn) / 2,
        drawn,
        false,
        pen..color = part.color,
      );
      if (part.art case final art? when drawn * radius > _badge * 2 + 6) {
        final middle = from + sweep / 2;
        badges.add((center + Offset(cos(middle), sin(middle)) * radius, art));
      }
      from += sweep;
    }
    for (final (at, art) in badges) {
      canvas.drawCircle(at, _badge, Paint()..color = badge);
      ArtStore.instance.paint(
        canvas,
        art,
        Rect.fromCenter(center: at, width: 26, height: 26),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.parts != parts ||
      old.turn != turn ||
      old.empty != empty ||
      old.badge != badge;
}

/// One share of the whole, around its object.
class ShareGauge extends StatelessWidget {
  const ShareGauge(this.value, {required this.color, this.art, super.key});

  /// From 0 to 1.
  final double value;
  final Color color;
  final Art? art;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: CustomPaint(
      painter: _GaugePainter(value, color),
      child: switch (art) {
        null => null,
        final art => Center(child: ArtImage(art, size: 28)),
      },
    ),
  );
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.value, this.color);

  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 4.0;
    final box = (Offset.zero & size).deflate(width / 2);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    canvas
      ..drawArc(
        box,
        0,
        2 * pi,
        false,
        pen..color = color.withValues(alpha: .18),
      )
      ..drawArc(
        box,
        -pi / 2,
        2 * pi * value.clamp(.005, 1),
        false,
        pen..color = color,
      );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.value != value || old.color != color;
}
