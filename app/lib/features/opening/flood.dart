import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/mark.dart';
import '../../core/milego_colors.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';

/// The bars of the phone over the green flood.
final floodBars = systemBars(isTopDark: true, isBottomDark: true);

/// As in `splash_mark.xml`.
const splashMarkSize = 144.0;

/// The same image as Android's own opening screen. The clasp only moves once
/// the wait is long enough to be felt.
class Flood extends StatefulWidget {
  const Flood({super.key});

  @override
  State<Flood> createState() => _FloodState();
}

class _FloodState extends State<Flood> with SingleTickerProviderStateMixin {
  static const _patience = Duration(milliseconds: 600);
  static const _every = Duration(milliseconds: 1400);

  late final _wait = AnimationController(vsync: this, duration: _every);
  late final _clasp = _wait.drive(
    OutAndBack(
      height: -10,
      out: Motion.short,
      total: _every,
      spring: Motion.claspSpring,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.isReduced(context)) {
      _wait
        ..stop()
        ..value = 0;
    } else if (!_wait.isAnimating) {
      _start();
    }
  }

  Future<void> _start() async {
    try {
      await _wait
          .animateTo(1, duration: _patience, curve: const Threshold(1))
          .orCancel;
      await _wait.repeat().orCancel;
    } on TickerCanceled {
      return;
    }
  }

  @override
  void dispose() {
    _wait.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: floodBars,
    child: ColoredBox(
      color: MilegoColors.palm,
      child: CustomPaint(size: Size.infinite, painter: _FloodPainter(_clasp)),
    ),
  );
}

class _FloodPainter extends CustomPainter {
  _FloodPainter(this.clasp) : super(repaint: clasp);

  final Animation<double> clasp;

  @override
  void paint(Canvas canvas, Size size) => paintMark(
    canvas,
    markBoxAt(size.center(Offset.zero), splashMarkSize),
    letter: MilegoColors.onPalm,
    clasp: MilegoColors.claspOnPalm,
    claspOffset: clasp.value,
  );

  @override
  bool shouldRepaint(_FloodPainter old) => old.clasp != clasp;
}
