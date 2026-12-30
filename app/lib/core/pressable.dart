import 'package:material_ui/material_ui.dart';

import 'milego_colors.dart';
import 'motion.dart';

/// Anything that can be touched and is not a button: it shrinks a little and
/// darkens under the finger.
class Pressable extends StatefulWidget {
  const Pressable({
    required this.onTap,
    required this.child,
    required this.radius,
    this.inkInset = EdgeInsets.zero,
    this.ink,
    this.holdsButtons = false,
    super.key,
  });

  final VoidCallback? onTap;
  final Widget child;
  final double radius;

  /// What is left out of the darkened shape.
  final EdgeInsets inkInset;
  final Color? ink;

  /// Whether other buttons are inside: they keep a name of their own.
  final bool holdsButtons;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final _press = AnimationController(
    vsync: this,
    duration: Motion.press,
    reverseDuration: Motion.release,
  );
  late final _scale = Tween(
    begin: 1.0,
    end: .97,
  ).animate(CurvedAnimation(parent: _press, curve: Curves.easeOut));
  bool _isFocused = false;

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _onPress(bool isPressed) {
    if (Motion.isReduced(context)) {
      _press.value = isPressed ? 1 : 0;
    } else {
      isPressed ? _press.forward() : _press.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isReduced = Motion.isReduced(context);
    final content = CustomPaint(
      foregroundPainter: _InkPainter(
        press: _press,
        ink: widget.ink ?? c.ink,
        radius: widget.radius,
        inset: widget.inkInset,
        ring: _isFocused ? c.ink : null,
      ),
      child: widget.child,
    );
    final result = Semantics(
      button: widget.onTap != null,
      enabled: widget.onTap == null ? null : true,
      child: InkWell(
        onTap: widget.onTap,
        onHighlightChanged: _onPress,
        onFocusChange: (isFocused) => setState(
          () => _isFocused =
              isFocused &&
              FocusManager.instance.highlightMode ==
                  FocusHighlightMode.traditional,
        ),
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        highlightColor: Colors.transparent,
        child: isReduced
            ? content
            : ScaleTransition(scale: _scale, child: content),
      ),
    );
    return widget.holdsButtons ? result : MergeSemantics(child: result);
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter({
    required this.press,
    required this.ink,
    required this.radius,
    required this.inset,
    required this.ring,
  }) : super(repaint: press);

  final Animation<double> press;
  final Color ink;
  final double radius;
  final EdgeInsets inset;
  final Color? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final box = inset.deflateRect(Offset.zero & size);
    if (press.value > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, Radius.circular(radius)),
        Paint()..color = ink.withValues(alpha: .08 * press.value),
      );
    }
    if (ring case final ring?) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(box.inflate(3), Radius.circular(radius + 3)),
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_InkPainter old) =>
      old.ink != ink ||
      old.radius != radius ||
      old.inset != inset ||
      old.ring != ring;
}
