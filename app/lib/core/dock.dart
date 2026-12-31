import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// How far the floating button is from the bar below them.
const dockGap = 12.0;

/// The height of what floats above the tabs, if anything, for what scrolls
/// behind: its last item has to clear them.
class DockScope extends InheritedNotifier<ValueNotifier<double>> {
  const DockScope({
    required ValueNotifier<double> super.notifier,
    required super.child,
    super.key,
  });

  /// What to leave free at the end of a tab.
  static double clearanceOf(BuildContext context) {
    final dock = context
        .dependOnInheritedWidgetOfExactType<DockScope>()
        ?.notifier
        ?.value;
    return MediaQuery.paddingOf(context).bottom +
        (dock == null || dock == 0 ? 0 : dockGap + dock) +
        20;
  }
}

/// Tells how high its child is, after each layout that changes it.
class Measured extends SingleChildRenderObjectWidget {
  const Measured({required this.height, required super.child, super.key});

  final ValueNotifier<double> height;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasured(height);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderMeasured).height = height;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.height);

  ValueNotifier<double> height;

  @override
  void performLayout() {
    super.performLayout();
    final measured = size.height;
    if (measured == height.value) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) height.value = size.height;
    });
  }
}
