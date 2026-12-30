import 'dart:math';

import 'package:flutter/physics.dart';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'milego_colors.dart';
import 'motion.dart';

/// Where the stitches run: one arch between two stops.
@visibleForTesting
final class StitchPath {
  StitchPath({
    required this.width,
    required this.height,
    List<double> stops = const [],
  }) : stops = [
         0,
         ...{
           for (final s in stops)
             if (s > 0 && s < 1) s,
         }.toList()..sort(),
         1,
       ];

  static const _margin = 12.0;

  final double width;
  final double height;

  /// From 0 to 1, both included.
  final List<double> stops;

  double get base => height + 14;

  double xOf(double progress) => _margin + progress * (width - 2 * _margin);

  Rect _arch(double a, double b) {
    final left = xOf(a);
    final right = xOf(b);
    final rise = min(height, .42 * (right - left));
    return Rect.fromLTRB(left, base - rise, right, base + rise);
  }

  /// The angle walked in an arch, from 0 to pi.
  double _angle(double a, double b, double progress) =>
      acos((1 - 2 * (progress - a) / (b - a)).clamp(-1, 1));

  /// On the arch, above [progress].
  Offset pointAt(double progress) {
    final p = progress.clamp(0.0, 1.0);
    for (var i = 0; i + 1 < stops.length; i++) {
      final (a, b) = (stops[i], stops[i + 1]);
      if (p > b || p == b && b < 1) continue;
      final arch = _arch(a, b);
      final angle = _angle(a, b, p);
      return Offset(
        arch.center.dx - arch.width / 2 * cos(angle),
        base - arch.height / 2 * sin(angle),
      );
    }
    return Offset(xOf(1), base);
  }

  /// What is gathered, then what is still to come.
  (Path, Path) split(double progress) {
    final done = Path();
    final future = Path();
    for (var i = 0; i + 1 < stops.length; i++) {
      final (a, b) = (stops[i], stops[i + 1]);
      final angle = _angle(a, b, progress);
      final arch = _arch(a, b);
      if (angle > 0) done.addArc(arch, pi, angle);
      if (angle < pi) future.addArc(arch, pi + angle, pi - angle);
    }
    return (done, future);
  }
}

/// The way to the project: solid where the money is gathered, stitched where
/// it is not, with the clasp in between. The text next to it says the same.
class StitchTrack extends StatefulWidget {
  const StitchTrack({
    required this.progress,
    this.stops = const [],
    this.height = 34,
    this.isPaused = false,
    super.key,
  });

  /// From 0 to 1.
  final double progress;

  /// The milestones, from 0 to 1.
  final List<double> stops;
  final double height;
  final bool isPaused;

  @override
  State<StitchTrack> createState() => _StitchTrackState();
}

class _StitchTrackState extends State<StitchTrack>
    with TickerProviderStateMixin, PlaysOnChange {
  late final _progress = AnimationController(
    vsync: this,
    value: widget.progress.clamp(0, 1),
  );

  /// The clasp as it settles, 1 at rest.
  late final _clasp = AnimationController.unbounded(vsync: this, value: 1);
  int _plays = 0;

  @override
  void dispose() {
    _progress.dispose();
    _clasp.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(StitchTrack old) {
    super.didUpdateWidget(old);
    if (old.progress != widget.progress) changed();
  }

  @override
  void skip() => _progress.value = widget.progress.clamp(0, 1);

  @override
  Future<void> play(Duration delay) async {
    final turn = ++_plays;
    final from = _progress.value;
    final target = widget.progress.clamp(0.0, 1.0);
    final total = Motion.long + delay;
    try {
      await _progress
          .animateTo(
            target,
            duration: total,
            curve: Interval(
              delay.inMicroseconds / total.inMicroseconds,
              1,
              curve: Motion.become,
            ),
          )
          .orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted || turn != _plays) return;
    final hasPassedStop = widget.stops.any((s) => from < s && s <= target);
    hasPassedStop || from < 1 && target == 1 ? Touch.reached() : Touch.saved();
    _clasp
      ..value = 1.15
      ..animateWith(SpringSimulation(Motion.claspSpring, 1.15, 1, 0));
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size(double.infinity, widget.height + 26),
        painter: _TrackPainter(
          progress: _progress,
          clasp: _clasp,
          stops: widget.stops,
          height: widget.height,
          isPaused: widget.isPaused,
        ),
      ),
    ),
  );
}

class _TrackPainter extends CustomPainter {
  _TrackPainter({
    required this.progress,
    required this.clasp,
    required this.stops,
    required this.height,
    required this.isPaused,
  }) : super(repaint: Listenable.merge([progress, clasp]));

  final Animation<double> progress;
  final Animation<double> clasp;
  final List<double> stops;
  final double height;
  final bool isPaused;

  @override
  void paint(Canvas canvas, Size size) {
    final path = StitchPath(width: size.width, height: height, stops: stops);
    final p = progress.value;
    final solid = isPaused ? MilegoColors.futureOnPalm : MilegoColors.onPalm;
    const future = MilegoColors.futureOnPalm;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final (done, toCome) = path.split(p);
    canvas
      ..drawPath(
        dashed(toCome, dash: 7, gap: 8),
        line
          ..color = future
          ..strokeWidth = 3.5,
      )
      ..drawPath(
        done,
        line
          ..color = solid
          ..strokeWidth = 4.5,
      );

    final halo = Paint()..color = MilegoColors.palm;
    for (final s in path.stops.take(path.stops.length - 1)) {
      final centre = Offset(path.xOf(s), path.base);
      final isReached = s <= p;
      canvas
        ..drawCircle(centre, 7, halo)
        ..drawCircle(
          centre,
          5.5,
          Paint()
            ..color = isReached ? solid : future
            ..style = isReached ? PaintingStyle.fill : PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      if (isReached) {
        canvas.drawCircle(centre, 7, Paint()..color = solid);
      }
    }
    final end = Offset(path.xOf(1), path.base);
    canvas
      ..drawCircle(end, 10, halo)
      ..drawCircle(
        end,
        8,
        Paint()
          ..color = solid
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );

    final at = path.pointAt(p);
    canvas
      ..drawCircle(at, 13.5, halo)
      ..drawCircle(
        at,
        9.5 * clasp.value,
        Paint()
          ..color = isPaused ? MilegoColors.onPalm : MilegoColors.claspOnPalm,
      );
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      !listEquals(old.stops, stops) ||
      old.height != height ||
      old.isPaused != isPaused;
}

/// Cuts [path] into stitches.
Path dashed(Path path, {required double dash, required double gap}) {
  final result = Path();
  for (final metric in path.computeMetrics()) {
    for (var at = 0.0; at < metric.length; at += dash + gap) {
      result.addPath(
        metric.extractPath(at, min(at + dash, metric.length)),
        Offset.zero,
      );
    }
  }
  return result;
}
