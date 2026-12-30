import 'package:material_ui/material_ui.dart';

import 'milego_colors.dart';

/// How far something is. The words next to it say the same.
class ProgressLine extends StatelessWidget {
  const ProgressLine(this.value, {this.height = 8, this.color, super.key});

  /// From 0 to 1.
  final double value;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final front = color ?? c.action;
    final corners = BorderRadius.circular(height / 2);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color == null ? c.sunken : front.withValues(alpha: .16),
            borderRadius: corners,
          ),
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: value.clamp(0, 1),
            child: DecoratedBox(
              decoration: BoxDecoration(color: front, borderRadius: corners),
            ),
          ),
        ),
      ),
    );
  }
}
