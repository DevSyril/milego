import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/envelope_paper.dart';
import '../../core/milego_colors.dart';
import '../../core/motion.dart';
import '../../core/stitch_track.dart';

/// The drawing is made in a box of 390 × 470, and fills this part of it.
const _drawn = Rect.fromLTRB(22, 8, 368, 444);

/// The greens of the satchel. Its strap is the darkest: it must never be taken
/// for the paper behind it, and the clasp stands out on it.
const _handleColor = Color(0xFF0C7552);
const _inside = Color(0xFF003B29);
const _body = Color(0xFF0E8560);
const _flap = Color(0xFF17986F);
const _strap = Color(0xFF064A36);
const _stitch = Color(0xFF7FD9B5);

/// Three papers, told apart without a line.
const _frontPaper = Color(0xFFFFFFFF);
const _leftPaper = Color(0xFFE3ECE7);
const _rightPaper = Color(0xFFD5E2DB);

/// When each thing happens, in milliseconds since the welcome appeared.
abstract final class WelcomeTiming {
  static const total = Duration(milliseconds: 1700);
  static const button = 300;
  static const satchel = 300;
  static const envelopes = [560, 660, 760];
  static const strap = 1040;

  /// From 0 to 1, [duration] long, from [start].
  static double part(double t, int start, int duration, [Curve? curve]) {
    final p = ((t * total.inMilliseconds - start) / duration).clamp(0.0, 1.0);
    return curve == null ? p : curve.transform(p);
  }
}

/// The open satchel, then its front envelope growing into the example.
/// [page] goes from 0, the satchel, to 1, the envelope, to 2, nothing.
class SatchelPainter extends CustomPainter {
  SatchelPainter({
    required this.intro,
    required this.page,
    required this.isReduced,
    required this.envelopeBox,
  }) : super(repaint: Listenable.merge([intro, page, ArtStore.instance]));

  final Animation<double> intro;
  final Animation<double> page;

  /// Fades instead of moving.
  final bool isReduced;

  /// Where the envelope ends.
  final Rect envelopeBox;

  static final _handlePath = Path()
    ..moveTo(98, 250)
    ..cubicTo(70, 60, 130, 18, 195, 18)
    ..relativeCubicTo(65, 0, 125, 42, 97, 232);
  static final _handleStitch = dashed(_handlePath, dash: 7, gap: 8);
  static final _insidePath = Path()
    ..moveTo(34, 236)
    ..relativeQuadraticBezierTo(0, -18, 18, -18)
    ..relativeLineTo(286, 0)
    ..relativeQuadraticBezierTo(18, 0, 18, 18)
    ..relativeLineTo(0, 60)
    ..lineTo(34, 296)
    ..close();

  static Path _front() => Path()
    ..moveTo(22, 282)
    ..relativeQuadraticBezierTo(0, -16, 16, -14)
    ..relativeQuadraticBezierTo(157, 26, 314, 0)
    ..relativeQuadraticBezierTo(16, -2, 16, 14);
  static final _bodyPath = _front()
    ..relativeLineTo(0, 106)
    ..relativeQuadraticBezierTo(0, 56, -56, 56)
    ..lineTo(78, 444)
    ..relativeQuadraticBezierTo(-56, 0, -56, -56)
    ..close();
  static final _flapPath = _front()
    ..relativeLineTo(0, 16)
    ..relativeQuadraticBezierTo(-173, 30, -346, 0)
    ..close();
  static final _bodyStitch = dashed(
    Path()
      ..moveTo(38, 316)
      ..relativeQuadraticBezierTo(157, 24, 314, 0)
      ..relativeLineTo(0, 70)
      ..relativeQuadraticBezierTo(0, 42, -42, 42)
      ..lineTo(80, 428)
      ..relativeQuadraticBezierTo(-42, 0, -42, -42)
      ..close(),
    dash: 8,
    gap: 9,
  );
  static final _strapPath = Path()
    ..moveTo(165, 262)
    ..lineTo(225, 262)
    ..lineTo(225, 328)
    ..relativeArcToPoint(
      const Offset(-60, 0),
      radius: const Radius.circular(30),
    )
    ..close();
  static final _strapStitch = dashed(
    Path()
      ..moveTo(171, 268)
      ..lineTo(171, 328)
      ..relativeArcToPoint(
        const Offset(48, 0),
        radius: const Radius.circular(24),
        clockwise: false,
      )
      ..lineTo(219, 268),
    dash: 5,
    gap: 6,
  );

  static final _satchelSpring = SpringCurve(
    Motion.pocketSpring,
    const Duration(milliseconds: 420),
  );
  static final _claspSpring = SpringCurve(
    Motion.claspSpring,
    const Duration(milliseconds: 500),
  );

  /// How far above its place an envelope still is.
  double _drop(int index) {
    final t = WelcomeTiming.part(
      intro.value,
      WelcomeTiming.envelopes[index],
      600,
    );
    if (t >= 1) return 0;
    const fall = 260 / 600;
    if (t < fall) return -220 * (1 - Curves.easeIn.transform(t / fall));
    // It sinks a little, then the satchel holds it.
    final after = (t - fall) / (1 - fall);
    return 9 *
        (after < .25
            ? Curves.easeOut.transform(after / .25)
            : 1 - Curves.easeInOut.transform((after - .25) / .75));
  }

  double _shown(int index) =>
      WelcomeTiming.part(intro.value, WelcomeTiming.envelopes[index], 120);

  @override
  void paint(Canvas canvas, Size size) {
    final p = page.value.clamp(0.0, 1.0);
    final left = (page.value - 1).clamp(0.0, 1.0);
    final scale = [
      size.width / _drawn.width,
      size.height / _drawn.height,
      .95,
    ].reduce((a, b) => a < b ? a : b);
    final origin = Offset(
      size.width / 2 - 195 * scale,
      (size.height - _drawn.height * scale) / 2 - _drawn.top * scale,
    );

    final satchel = 1 - const Interval(.5, .9).transform(p);
    final rise =
        1 -
        WelcomeTiming.part(
          intro.value,
          WelcomeTiming.satchel,
          420,
          _satchelSpring,
        );
    final risen = WelcomeTiming.part(intro.value, WelcomeTiming.satchel, 160);
    final down = isReduced
        ? 0.0
        : size.height * (1.1 * Curves.easeInOut.transform(p) + .6 * rise);

    void layer(double opacity, void Function() draw) {
      if (opacity <= 0) return;
      if (opacity >= 1) return draw();
      canvas.saveLayer(
        null,
        Paint()..color = Colors.black.withValues(alpha: opacity),
      );
      draw();
      canvas.restore();
    }

    void inSatchel(void Function() draw) {
      canvas
        ..save()
        ..translate(origin.dx, origin.dy + down)
        ..scale(scale);
      draw();
      canvas.restore();
    }

    void back() => inSatchel(() {
      _paintBack(canvas);
      _paintEnvelope(canvas, 0, Art.transport, _leftPaper);
      _paintEnvelope(canvas, 2, Art.phone, _rightPaper);
    });
    void front() => inSatchel(() => _paintFront(canvas));
    void centre() => layer(
      _shown(1) * (1 - Curves.easeOut.transform(left)),
      () => _paintCentre(canvas, size, origin, scale, p),
    );

    if (satchel * risen >= 1) {
      back();
      centre();
      front();
    } else {
      // Fades as one thing: nothing shows through it. The front envelope is
      // either not there yet or already out.
      layer(satchel * risen, () {
        back();
        front();
      });
      centre();
    }
  }

  void _paintBack(Canvas canvas) => canvas
    ..drawPath(
      _handlePath,
      Paint()
        ..color = _handleColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20,
    )
    ..drawPath(
      _handleStitch,
      Paint()
        ..color = const Color(0xB25FC39A)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.5,
    )
    ..drawPath(_insidePath, Paint()..color = _inside);

  void _paintEnvelope(Canvas canvas, int index, Art art, Color paper) {
    final isLeft = index == 0;
    final size = Size(isLeft ? 152 : 148, 170);
    final at = isLeft ? const Offset(24, 168) : const Offset(214, 160);
    layerIn(canvas, _shown(index), () {
      canvas
        ..save()
        ..translate(
          at.dx + size.width / 2,
          at.dy + size.height / 2 + _drop(index),
        )
        ..rotate((isLeft ? -9 : 8) * 3.14159 / 180)
        ..translate(-size.width / 2, -size.height / 2);
      paintEnvelope(
        canvas,
        size,
        art: art,
        lining: art.lining(isDark: false),
        paper: paper,
        top: 66,
        objectSize: 104,
        shade: .16,
      );
      canvas.restore();
    });
  }

  static void layerIn(Canvas canvas, double opacity, void Function() draw) {
    if (opacity <= 0) return;
    if (opacity >= 1) return draw();
    canvas.saveLayer(
      null,
      Paint()..color = Colors.black.withValues(alpha: opacity),
    );
    draw();
    canvas.restore();
  }

  /// The same envelope in the satchel and on its own.
  void _paintCentre(
    Canvas canvas,
    Size size,
    Offset origin,
    double scale,
    double p,
  ) {
    const own = 156 / 250;
    final grown = isReduced ? p.roundToDouble() : Curves.easeInOut.transform(p);
    final height = 272 - 22 * grown;
    final from = origin + const Offset(117 + 78, 112) * scale;
    final top = Offset.lerp(from, envelopeBox.topCenter, grown)!;
    final k = own * scale + (envelopeBox.width / 250 - own * scale) * grown;
    canvas
      ..save()
      ..translate(top.dx, top.dy + _drop(1) * scale)
      ..rotate(-3.14159 / 180 * (1 - grown))
      ..scale(k)
      ..translate(-125, 0);
    // A soft edge, over the envelopes behind.
    final edge = envelopeFront(Size(250, height), 106 - 10 * grown);
    canvas.drawPath(
      edge,
      Paint()
        ..color = MilegoColors.shade.withValues(alpha: .16 * (1 - grown))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );
    paintEnvelope(
      canvas,
      Size(250, height),
      art: Art.food,
      lining: Art.food.lining(isDark: false),
      paper: _frontPaper,
      top: 106 - 10 * grown,
      objectSize: 167 - 17 * grown,
    );
    canvas.restore();
  }

  void _paintFront(Canvas canvas) {
    canvas
      ..drawPath(_bodyPath, Paint()..color = _body)
      ..drawPath(_flapPath, Paint()..color = _flap)
      ..drawPath(
        _bodyStitch,
        Paint()
          ..color = _stitch.withValues(alpha: .75)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.6,
      );
    final closed = WelcomeTiming.part(
      intro.value,
      WelcomeTiming.strap,
      160,
      Curves.easeOut,
    );
    if (closed <= 0) return;
    canvas
      ..save()
      ..translate(0, 262)
      ..scale(1, closed)
      ..translate(0, -262)
      ..drawPath(_strapPath, Paint()..color = _strap)
      ..drawPath(
        _strapStitch,
        Paint()
          ..color = _stitch.withValues(alpha: .6)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2,
      )
      ..restore();
    final clasp = WelcomeTiming.part(
      intro.value,
      WelcomeTiming.strap + 80,
      500,
      _claspSpring,
    );
    canvas.drawCircle(
      Offset(195, 262 + 66 * closed),
      15 * clasp,
      Paint()..color = MilegoColors.claspOnPalm,
    );
  }

  @override
  bool shouldRepaint(SatchelPainter old) =>
      old.envelopeBox != envelopeBox || old.isReduced != isReduced;
}
