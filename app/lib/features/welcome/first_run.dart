import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../setup/setup_screen.dart';
import 'welcome_screen.dart';

/// The welcome, then the setup above it. Both stay alive: going back to the
/// welcome loses nothing of what was typed.
class FirstRun extends StatefulWidget {
  const FirstRun({super.key});

  @override
  State<FirstRun> createState() => _FirstRunState();
}

class _FirstRunState extends State<FirstRun>
    with SingleTickerProviderStateMixin {
  late final _opening = AnimationController(
    vsync: this,
    duration: Motion.open,
    reverseDuration: Motion.medium,
  )..addStatusListener((_) => setState(() {}));

  final _firstField = FocusNode();
  Rect _button = Rect.zero;
  bool _isSettingUp = false;
  bool _hasStarted = false;

  @override
  void dispose() {
    _opening.dispose();
    _firstField.dispose();
    super.dispose();
  }

  Future<void> _start(BuildContext button) async {
    final box = button.findRenderObject()! as RenderBox;
    final isFirst = !_hasStarted;
    setState(() {
      _button = box.localToGlobal(Offset.zero) & box.size;
      _isSettingUp = _hasStarted = true;
    });
    if (Motion.isReduced(context)) {
      _opening.value = 1;
    } else {
      await _opening.forward().orCancel.catchError((_) {});
    }
    // The keyboard would slow the movement down.
    if (mounted && _isSettingUp && isFirst) _firstField.requestFocus();
  }

  void _back() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSettingUp = false);
    Motion.isReduced(context) ? _opening.value = 0 : _opening.reverse();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      _Layer(
        isPainted: !_opening.isCompleted,
        isActive: !_isSettingUp,
        child: WelcomeScreen(onStart: _start),
      ),
      if (_hasStarted)
        _Layer(
          isPainted: !_opening.isDismissed || _isSettingUp,
          isActive: _isSettingUp,
          child: Uncovering(
            _opening,
            from: _button,
            face: Colors.white,
            child: SetupScreen(
              isActive: _isSettingUp,
              firstField: _firstField,
              onBack: _back,
            ),
          ),
        ),
    ],
  );
}

/// Always the same widgets around [child], or it would forget its state.
class _Layer extends StatelessWidget {
  const _Layer({
    required this.isPainted,
    required this.isActive,
    required this.child,
  });

  final bool isPainted;
  final bool isActive;
  final Widget child;

  @override
  Widget build(BuildContext context) => Offstage(
    offstage: !isPainted,
    child: TickerMode(
      enabled: isPainted,
      child: ExcludeFocus(
        excluding: !isActive,
        child: ExcludeSemantics(
          excluding: !isActive,
          child: IgnorePointer(ignoring: !isActive, child: child),
        ),
      ),
    ),
  );
}
