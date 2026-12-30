import 'package:material_ui/material_ui.dart';

import 'milego_colors.dart';
import 'theme.dart';

/// The mark is drawn in a box of 96, its optical centre above the middle.
const _box = 96.0;
const markOpticalCentre = Offset(48 / _box, 44.4 / _box);

final _handle = Path()
  ..moveTo(34, 24)
  ..relativeLineTo(0, -2)
  ..relativeArcToPoint(const Offset(28, 0), radius: const Radius.circular(14))
  ..relativeLineTo(0, 2);

final _body = () {
  const shoulder = Radius.circular(20);
  const foot = Radius.circular(6.5);
  const arch = Radius.circular(9.25);
  return Path()
    ..moveTo(30, 23)
    ..relativeLineTo(36, 0)
    ..relativeArcToPoint(const Offset(20, 20), radius: shoulder)
    ..relativeLineTo(0, 35)
    ..relativeArcToPoint(const Offset(-13, 0), radius: foot)
    ..lineTo(73, 52)
    ..relativeArcToPoint(const Offset(-18.5, 0), radius: arch, clockwise: false)
    ..relativeLineTo(0, 8)
    ..relativeArcToPoint(const Offset(-13, 0), radius: foot)
    ..relativeLineTo(0, -8)
    ..relativeArcToPoint(const Offset(-18.5, 0), radius: arch, clockwise: false)
    ..relativeLineTo(0, 26)
    ..relativeArcToPoint(const Offset(-13, 0), radius: foot)
    ..lineTo(10, 43)
    ..relativeArcToPoint(const Offset(20, -20), radius: shoulder)
    ..close();
}();

/// An m that is also a satchel. [claspOffset] is in the size of the screen.
void paintMark(
  Canvas canvas,
  Rect box, {
  required Color letter,
  required Color clasp,
  double claspOffset = 0,
}) {
  final scale = box.width / _box;
  canvas
    ..save()
    ..translate(box.left, box.top)
    ..scale(scale)
    ..drawPath(
      _handle,
      Paint()
        ..color = letter
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.5
        ..strokeCap = StrokeCap.round,
    )
    ..drawPath(_body, Paint()..color = letter)
    ..drawCircle(
      Offset(48, 77.5 + claspOffset / scale),
      7,
      Paint()..color = clasp,
    )
    ..restore();
}

/// The box of a mark of [size] whose optical centre is at [centre].
Rect markBoxAt(Offset centre, double size) => Rect.fromLTWH(
  centre.dx - markOpticalCentre.dx * size,
  centre.dy - markOpticalCentre.dy * size,
  size,
  size,
);

class MilegoMark extends StatelessWidget {
  const MilegoMark({
    required this.size,
    this.onFlood = false,
    this.claspOffset,
    this.loosened = 0,
    super.key,
  });

  final double size;
  final bool onFlood;

  /// How far the clasp is from its place, when it moves.
  final Animation<double>? claspOffset;

  /// The same, when it does not.
  final double loosened;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      size: Size.square(size),
      painter: _MarkPainter(
        letter: onFlood ? MilegoColors.onPalm : c.action,
        clasp: onFlood ? MilegoColors.claspOnPalm : c.clasp,
        offset: claspOffset,
        loosened: loosened,
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({
    required this.letter,
    required this.clasp,
    required this.offset,
    required this.loosened,
  }) : super(repaint: offset);

  final Color letter;
  final Color clasp;
  final Animation<double>? offset;
  final double loosened;

  @override
  void paint(Canvas canvas, Size size) => paintMark(
    canvas,
    Offset.zero & size,
    letter: letter,
    clasp: clasp,
    claspOffset: offset?.value ?? loosened,
  );

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.letter != letter ||
      old.clasp != clasp ||
      old.offset != offset ||
      old.loosened != loosened;
}

/// The mark and the name, as a header.
class Logotype extends StatelessWidget {
  const Logotype({this.onFlood = false, this.showsMark = true, super.key});

  static const markSize = 34.0;

  final bool onFlood;

  /// False while the mark is still flying to its place.
  final bool showsMark;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Visibility(
        visible: showsMark,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: MilegoMark(size: markSize, onFlood: onFlood),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          'Milego',
          style: context.moreText.logo.copyWith(
            color: onFlood ? MilegoColors.onPalm : null,
          ),
        ),
      ),
    ],
  );
}
