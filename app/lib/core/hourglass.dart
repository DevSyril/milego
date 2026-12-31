import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'milego_colors.dart';
import 'motion.dart';

/// How high the sand stands in the top and the bottom bulbs, from 0 to 1,
/// once the share [elapsed] of the time is gone. The bulbs are narrow at the
/// neck, so the heights do not follow the time evenly.
(double, double) sandLevels(double elapsed) =>
    (sqrt(1 - elapsed), 1 - sqrt(1 - elapsed));

/// The time left until a deadline, over the green flood. The sand runs once
/// when it appears, then rests. The text next to it says the same.
class Hourglass extends StatefulWidget {
  const Hourglass({required this.elapsed, this.height = 60, super.key});

  /// From 0 to 1.
  final double elapsed;
  final double height;

  @override
  State<Hourglass> createState() => _HourglassState();
}

class _HourglassState extends State<Hourglass>
    with SingleTickerProviderStateMixin {
  late final _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.isReduced(context)) {
      _run.value = 1;
    } else if (_run.isDismissed) {
      _run.forward();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size(widget.height * .7, widget.height),
        painter: _HourglassPainter(_run, widget.elapsed.clamp(0, 1)),
      ),
    ),
  );
}

class _HourglassPainter extends CustomPainter {
  _HourglassPainter(this.run, this.elapsed) : super(repaint: run);

  final Animation<double> run;
  final double elapsed;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final line = h * .06;
    final top = line;
    final bottom = h - line;
    final middle = h / 2;
    final left = w * .14;
    final right = w - left;
    final neck = w * .05;

    /// One bulb, from its cap to the neck.
    Path bulb(double cap) {
      final bend = cap + (middle - cap) * .62;
      return Path()
        ..moveTo(left, cap)
        ..cubicTo(left, bend, w / 2 - neck, bend, w / 2 - neck, middle)
        ..lineTo(w / 2 + neck, middle)
        ..cubicTo(w / 2 + neck, bend, right, bend, right, cap)
        ..close();
    }

    final sand = Paint()..color = MilegoColors.claspOnPalm;
    final (above, below) = sandLevels(
      elapsed * Motion.become.transform(run.value),
    );
    void fill(double cap, double from, double to) => canvas
      ..save()
      ..clipPath(bulb(cap))
      ..drawRect(Rect.fromLTRB(0, from, w, to), sand)
      ..restore();
    final room = middle - top;
    fill(top, middle - room * above, middle);
    fill(bottom, bottom - room * below, bottom);
    if (run.isAnimating && above > 0) {
      canvas.drawRect(
        Rect.fromLTRB(w / 2 - 1, middle, w / 2 + 1, bottom),
        sand,
      );
    }

    final glass = Paint()
      ..color = MilegoColors.onPalm
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = line;
    canvas
      ..drawPath(bulb(top), glass..strokeWidth = line * .7)
      ..drawPath(bulb(bottom), glass);
    glass.strokeWidth = line * 1.4;
    for (final y in [top, bottom]) {
      canvas.drawLine(Offset(line, y), Offset(w - line, y), glass);
    }
  }

  @override
  bool shouldRepaint(_HourglassPainter old) => old.elapsed != elapsed;
}
