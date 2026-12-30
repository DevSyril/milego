import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'milego_colors.dart';
import 'theme.dart';

/// How deep the front of an envelope dips in the middle.
double envelopeDip(double width) => 14 * width / 171;

/// An open envelope: coloured lining, an object that sticks out, white front.
/// [top] is where the front starts.
void paintEnvelope(
  Canvas canvas,
  Size size, {
  required Art? art,
  required Color lining,
  required Color paper,
  required double top,
  required double objectSize,
  double objectOffset = 0,
  double shade = .1,
}) {
  final w = size.width;
  final c = w / 2;
  final dip = envelopeDip(w);
  canvas.drawPath(
    Path()
      ..moveTo(4, top + 16)
      ..lineTo(4, top + 4)
      ..quadraticBezierTo(4, top - 3, 10, top - 7)
      ..lineTo(c - 16, 12)
      ..quadraticBezierTo(c, 2, c + 16, 12)
      ..lineTo(w - 10, top - 7)
      ..quadraticBezierTo(w - 4, top - 3, w - 4, top + 4)
      ..lineTo(w - 4, top + 30)
      ..lineTo(4, top + 30)
      ..close(),
    Paint()..color = lining,
  );
  if (art != null) {
    ArtStore.instance.paint(
      canvas,
      art,
      Rect.fromLTWH(
        c - objectSize / 2,
        top + dip - objectSize * .74 + objectOffset,
        objectSize,
        objectSize,
      ),
    );
  }
  final front = envelopeFront(size, top);
  canvas
    ..drawPath(
      front.shift(const Offset(0, -2.5)),
      Paint()..color = MilegoColors.shade.withValues(alpha: shade),
    )
    ..drawPath(front, Paint()..color = paper);
}

/// The front of an envelope, where its text goes.
Path envelopeFront(Size size, double top) {
  final Size(width: w, height: h) = size;
  final c = w / 2;
  final dip = envelopeDip(w);
  const corner = Radius.circular(Radii.envelope);
  return Path()
    ..moveTo(0, top + 7)
    ..quadraticBezierTo(0, top - 3, 10, top)
    ..lineTo(c - 12, top + dip)
    ..quadraticBezierTo(c, top + dip + 4, c + 12, top + dip)
    ..lineTo(w - 10, top)
    ..quadraticBezierTo(w, top - 3, w, top + 7)
    ..lineTo(w, h - Radii.envelope)
    ..arcToPoint(Offset(w - Radii.envelope, h), radius: corner)
    ..lineTo(Radii.envelope, h)
    ..arcToPoint(Offset(0, h - Radii.envelope), radius: corner)
    ..close();
}

/// An envelope as large as its text needs: it grows, the text never spills.
class EnvelopePaper extends StatelessWidget {
  const EnvelopePaper({
    required this.art,
    required this.width,
    required this.child,
    this.top = 44,
    this.objectSize = 84,
    this.minHeight = 142,
    this.objectOffset,
    this.isEmpty = false,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 10, 14),
    this.lining,
    super.key,
  });

  /// Null when only the lining shows.
  final Art? art;
  final Color? lining;
  final double width;
  final double top;
  final double objectSize;
  final double minHeight;

  /// Moves the object, on top of its usual place.
  final Animation<double>? objectOffset;

  /// Whether the object is almost out of sight.
  final bool isEmpty;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      painter: _EnvelopePainter(
        art: art,
        lining: lining ?? (art ?? Art.other).lining(isDark: c.isDark),
        paper: c.paper,
        shade: c.isDark ? .35 : .1,
        top: top,
        objectSize: objectSize,
        offset: objectOffset,
        sunk: isEmpty ? objectSize * 22 / 84 : 0,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight, minWidth: width),
        child: Padding(
          padding: padding.copyWith(
            top: top + envelopeDip(width) + padding.top,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _EnvelopePainter extends CustomPainter {
  _EnvelopePainter({
    required this.art,
    required this.lining,
    required this.paper,
    required this.shade,
    required this.top,
    required this.objectSize,
    required this.offset,
    required this.sunk,
  }) : super(repaint: Listenable.merge([ArtStore.instance, offset]));

  final Art? art;
  final Color lining;
  final Color paper;
  final double shade;
  final double top;
  final double objectSize;
  final Animation<double>? offset;
  final double sunk;

  @override
  void paint(Canvas canvas, Size size) => paintEnvelope(
    canvas,
    size,
    art: art,
    lining: lining,
    paper: paper,
    shade: shade,
    top: top,
    objectSize: objectSize,
    objectOffset: sunk + (offset?.value ?? 0),
  );

  @override
  bool shouldRepaint(_EnvelopePainter old) =>
      old.art != art ||
      old.lining != lining ||
      old.paper != paper ||
      old.shade != shade ||
      old.top != top ||
      old.objectSize != objectSize ||
      old.offset != offset ||
      old.sunk != sunk;
}
