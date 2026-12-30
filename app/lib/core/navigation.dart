import 'package:material_ui/material_ui.dart';

import 'milego_colors.dart';
import 'motion.dart';
import 'theme.dart';

/// A screen to fill in and leave: it comes from the bottom.
abstract interface class Rises {}

/// Also removes the current message: it would cover the new screen. With
/// [from], the button there grows until it is the screen.
Future<T?> openScreen<T>(
  BuildContext context,
  Widget screen, {
  BuildContext? from,
  Color? face,
}) {
  ScaffoldMessenger.of(context).removeCurrentSnackBar();
  final rect = switch (from?.findRenderObject()) {
    final RenderBox box when box.hasSize =>
      box.localToGlobal(Offset.zero) & box.size,
    _ => null,
  };
  return Navigator.push<T>(
    context,
    MilegoRoute(
      screen,
      isReduced: Motion.isReduced(context),
      from: rect,
      face: face,
    ),
  );
}

class MilegoRoute<T> extends PageRoute<T> {
  MilegoRoute(this.screen, {required this.isReduced, this.from, this.face});

  final Widget screen;
  final bool isReduced;
  final Rect? from;

  /// The colour the screen grows from.
  final Color? face;

  bool get _rises => screen is Rises;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => isReduced
      ? Motion.fade
      : from != null
      ? Motion.open
      : _rises
      ? Motion.rise
      : Motion.medium;

  @override
  Duration get reverseTransitionDuration => isReduced
      ? Motion.fade
      : from != null
      ? Motion.medium
      : Motion.lower;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(scopesRoute: true, explicitChildNodes: true, child: screen);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (isReduced) return FadeTransition(opacity: animation, child: child);
    if (from case final from?) {
      return Uncovering(animation, from: from, face: face, child: child);
    }
    final curved = CurvedAnimation(
      parent: animation,
      curve: Motion.arrive,
      reverseCurve: Motion.leave.flipped,
    );
    if (_rises) {
      return SlideTransition(
        position: curved.drive(
          Tween(begin: const Offset(0, 1), end: Offset.zero),
        ),
        // A finger already there touches the right key.
        transformHitTests: false,
        child: child,
      );
    }
    return FadeTransition(
      opacity: curved,
      child: AnimatedBuilder(
        animation: curved,
        builder: (_, child) => Transform.translate(
          offset: Offset(32 * (1 - curved.value), 0),
          transformHitTests: false,
          child: child,
        ),
        child: child,
      ),
    );
  }
}

/// A button becomes a screen. The screen never moves: it is uncovered.
class Uncovering extends StatelessWidget {
  const Uncovering(
    this.animation, {
    required this.from,
    required this.face,
    required this.child,
    super.key,
  });

  final Animation<double> animation;
  final Rect from;
  final Color? face;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ground = context.colors.ground;
    final page = CurvedAnimation(
      parent: animation,
      curve: const Interval(.4, .85),
    );
    return AnimatedBuilder(
      animation: animation,
      builder: (_, child) => ClipPath(
        clipper: _RectClipper(from, Motion.become.transform(animation.value)),
        clipBehavior: animation.isCompleted ? Clip.none : Clip.antiAlias,
        child: ColoredBox(
          color: Color.lerp(
            face ?? ground,
            ground,
            const Interval(.2, .7).transform(animation.value),
          )!,
          child: child,
        ),
      ),
      child: FadeTransition(opacity: page, child: child),
    );
  }
}

class _RectClipper extends CustomClipper<Path> {
  _RectClipper(this.from, this.t);

  final Rect from;
  final double t;

  @override
  Path getClip(Size size) => Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.lerp(from, Offset.zero & size, t)!,
        Radius.circular(Radii.envelope * (1 - t)),
      ),
    );

  @override
  bool shouldReclip(_RectClipper old) => old.t != t || old.from != from;
}
