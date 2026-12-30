import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/mark.dart';
import '../../core/milego_colors.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../lock/lock_gate.dart';
import 'flood.dart';

/// What is ready behind the curtain.
enum Scene {
  /// The curtain becomes the project card.
  home,

  /// Begins with the very same image.
  welcome,
  problem,
}

enum _Phase { waiting, covering, covered, leaving, gone }

/// The green flood of the opening, above everything. It never holds anything
/// back: what is behind is built at once and already answers.
class Curtain extends ConsumerStatefulWidget {
  const Curtain({required this.child, super.key});

  final Widget child;

  static CurtainState? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_CurtainScope>()?.state;

  @override
  ConsumerState<Curtain> createState() => CurtainState();
}

class CurtainState extends ConsumerState<Curtain>
    with SingleTickerProviderStateMixin {
  static const _fade = Duration(milliseconds: 200);

  late final _move = AnimationController(vsync: this);
  _Phase _phase = _Phase.waiting;

  /// Where the flood comes from, or what it becomes. Null for a plain fade.
  Rect? _rect;
  double _radius = Radii.panel;
  bool _hasMark = true;
  BuildContext? _target;

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  Rect? _rectOf(BuildContext? context) {
    if (context == null || !context.mounted) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final screen = Offset.zero & MediaQuery.sizeOf(this.context);
    return screen.overlaps(rect) ? rect : null;
  }

  /// Spreads from [from] until it covers everything, before the home screen
  /// replaces the setup.
  Future<void> cover(BuildContext from) async {
    if (_phase != _Phase.gone || Motion.isReduced(context)) return;
    setState(() {
      _phase = _Phase.covering;
      _rect = _rectOf(from);
      _radius = Radii.button;
      _hasMark = false;
    });
    _move.duration = Motion.medium;
    await _move.forward(from: 0);
    if (mounted) setState(() => _phase = _Phase.covered);
  }

  /// Shows what was there again: nothing replaced it.
  void uncover() {
    if (_phase == _Phase.covered) open(Scene.problem);
  }

  /// Something can be seen behind.
  Future<void> open(Scene scene) async {
    if (_phase != _Phase.waiting && _phase != _Phase.covered) return;
    if (scene == Scene.welcome) return setState(() => _phase = _Phase.gone);
    final isReduced = Motion.isReduced(context);
    setState(() {
      _phase = _Phase.leaving;
      _radius = Radii.panel;
      _rect = scene == Scene.home && !isReduced && !ref.read(isHiddenProvider)
          ? _rectOf(_target)
          : null;
    });
    _move.duration = isReduced
        ? Motion.fade
        : _rect == null
        ? _fade
        : Motion.long;
    await _move.forward(from: 0);
    if (mounted) setState(() => _phase = _Phase.gone);
  }

  @override
  Widget build(BuildContext context) => _CurtainScope(
    state: this,
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_phase != _Phase.gone)
          Positioned.fill(
            child: ExcludeSemantics(
              child: IgnorePointer(
                ignoring: _phase == _Phase.leaving,
                child: AbsorbPointer(
                  child: _phase == _Phase.waiting
                      ? const Flood()
                      : RepaintBoundary(
                          child: CustomPaint(
                            painter: _CurtainPainter(
                              _move,
                              rect: _rect,
                              radius: _radius,
                              hasMark: _hasMark,
                              isLeaving: _phase == _Phase.leaving,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _CurtainScope extends InheritedWidget {
  const _CurtainScope({required this.state, required super.child});

  final CurtainState state;

  @override
  bool updateShouldNotify(_CurtainScope old) => false;
}

class _CurtainPainter extends CustomPainter {
  _CurtainPainter(
    this.move, {
    required this.rect,
    required this.radius,
    required this.hasMark,
    required this.isLeaving,
  }) : super(repaint: move);

  final Animation<double> move;
  final Rect? rect;
  final double radius;
  final bool hasMark;
  final bool isLeaving;

  @override
  void paint(Canvas canvas, Size size) {
    final screen = Offset.zero & size;
    final t = move.value;
    // 0 when the flood fills the screen, 1 when it is as small as [rect].
    final shrunk = isLeaving
        ? Motion.become.transform(t)
        : 1 - Motion.become.transform(t);
    final small = rect;
    final opacity = !isLeaving
        ? 1.0
        : small == null
        ? 1 - t
        // The card shows through its own colour at the end.
        : 1 - const Interval(.72, 1).transform(t);
    final flood = Paint()..color = MilegoColors.palm.withValues(alpha: opacity);
    if (small == null) {
      canvas.drawRect(screen, flood);
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.lerp(screen, small, shrunk)!,
          Radius.circular(radius * shrunk),
        ),
        flood,
      );
    }
    if (!hasMark) return;
    final markOpacity = small == null
        ? 1 - t
        : 1 -
              (t * Motion.long.inMilliseconds / Motion.fade.inMilliseconds)
                  .clamp(0.0, 1.0);
    if (markOpacity <= 0) return;
    paintMark(
      canvas,
      markBoxAt(screen.center, splashMarkSize),
      letter: MilegoColors.onPalm.withValues(alpha: markOpacity),
      clasp: MilegoColors.claspOnPalm.withValues(alpha: markOpacity),
    );
  }

  @override
  bool shouldRepaint(_CurtainPainter old) => true;
}

/// Tells the curtain that [scene] is on screen.
class OpensCurtain extends StatefulWidget {
  const OpensCurtain(this.scene, {required this.child, super.key});

  final Scene scene;
  final Widget child;

  @override
  State<OpensCurtain> createState() => _OpensCurtainState();
}

class _OpensCurtainState extends State<OpensCurtain> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Curtain.maybeOf(context)?.open(widget.scene);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// What the curtain becomes: the project card.
class CurtainTarget extends StatefulWidget {
  const CurtainTarget({required this.child, super.key});

  final Widget child;

  @override
  State<CurtainTarget> createState() => _CurtainTargetState();
}

class _CurtainTargetState extends State<CurtainTarget> {
  CurtainState? _curtain;

  @override
  void initState() {
    super.initState();
    _curtain = Curtain.maybeOf(context)?.._target = context;
  }

  @override
  void dispose() {
    if (_curtain?._target == context) _curtain?._target = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
