import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Movement shows what changed, or it does not exist.
abstract final class Motion {
  static const press = Duration(milliseconds: 90);
  static const release = Duration(milliseconds: 160);
  static const short = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 260);
  static const long = Duration(milliseconds: 420);
  static const rise = Duration(milliseconds: 240);
  static const lower = Duration(milliseconds: 180);
  static const open = Duration(milliseconds: 380);
  static const count = Duration(milliseconds: 500);

  /// What replaces every movement when the phone asks for none.
  static const fade = Duration(milliseconds: 120);

  /// What arrives.
  static const arrive = Cubic(.22, 1, .36, 1);

  /// What leaves.
  static const leave = Cubic(.4, 0, 1, 1);

  /// What becomes something else.
  static const become = Cubic(.3, 0, .1, 1);

  static const claspSpring = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 26,
  );
  static const pocketSpring = SpringDescription(
    mass: 1,
    stiffness: 380,
    damping: 32,
  );

  /// Whether the user asked the phone to remove animations.
  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [duration], or nothing when movements are reduced.
  static Duration of(BuildContext context, Duration duration) =>
      isReduced(context) ? Duration.zero : duration;
}

/// A spring seen as a curve, for a movement that is part of a longer one.
class SpringCurve extends Curve {
  SpringCurve(SpringDescription spring, this.duration)
    : _simulation = SpringSimulation(spring, 0, 1, 0);

  final Duration duration;
  final SpringSimulation _simulation;

  @override
  double transformInternal(double t) =>
      _simulation.x(t * duration.inMicroseconds / 1e6);
}

/// Goes away by [height], then comes back like a spring.
class OutAndBack extends Animatable<double> {
  OutAndBack({
    required this.height,
    required this.out,
    required this.total,
    required SpringDescription spring,
    this.delay = Duration.zero,
  }) : _spring = SpringSimulation(spring, 0, 1, 0);

  final double height;
  final Duration delay;
  final Duration out;

  /// All of it, [delay] included.
  final Duration total;
  final SpringSimulation _spring;

  @override
  double transform(double t) {
    if (t >= 1) return 0;
    final time = total * t - delay;
    if (time.isNegative) return 0;
    if (time < out) {
      final far = time.inMicroseconds / out.inMicroseconds;
      return height * Curves.easeOut.transform(far);
    }
    return height * (1 - _spring.x((time - out).inMicroseconds / 1e6));
  }
}

/// Gives its child the room it needs, little by little.
class Unfold extends StatelessWidget {
  const Unfold({required this.child, super.key});

  final Widget child;

  // An [AnimatedSize] without a duration is an error.
  @override
  Widget build(BuildContext context) => Motion.isReduced(context)
      ? child
      : AnimatedSize(
          duration: Motion.medium,
          curve: Motion.arrive,
          alignment: Alignment.topCenter,
          child: child,
        );
}

/// What the hand feels. Never used for an error.
abstract final class Touch {
  static void select() => HapticFeedback.selectionClick();
  static void saved() => HapticFeedback.lightImpact();
  static void reached() => HapticFeedback.mediumImpact();
}

/// Plays a movement when a value changes on screen, or as soon as its screen
/// comes back. Never when it first appears.
mixin PlaysOnChange<W extends StatefulWidget> on State<W> {
  bool _isShown = true;
  bool _isWaiting = false;
  Duration? _shownAt;

  /// Runs the movement, after [delay] when the screen above is still leaving.
  void play(Duration delay);

  /// Called when movements are reduced: shows the new value at once.
  void skip();

  /// To call from `didUpdateWidget`, once the value changed.
  void changed() {
    if (Motion.isReduced(context)) {
      skip();
    } else if (_isShown) {
      play(_delay());
    } else {
      _isWaiting = true;
    }
  }

  Duration _delay() {
    final shownAt = _shownAt;
    if (shownAt == null) return Duration.zero;
    final since = _now() - shownAt;
    return since < _leaving ? _leaving - since : Duration.zero;
  }

  static const _leaving = Duration(milliseconds: 140);

  Duration _now() => WidgetsBinding.instance.currentSystemFrameTimeStamp;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isShown = TickerMode.valuesOf(context).enabled;
    if (isShown == _isShown) return;
    _isShown = isShown;
    if (!isShown) return;
    _shownAt = _now();
    if (!_isWaiting) return;
    _isWaiting = false;
    Motion.isReduced(context) ? skip() : play(_leaving);
  }
}
