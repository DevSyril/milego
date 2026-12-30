import 'package:material_ui/material_ui.dart';

import 'layout.dart';
import 'milego_colors.dart';

/// The main action of a screen, always visible above the keyboard.
class BottomAction extends StatelessWidget {
  const BottomAction({
    required this.label,
    required this.onPressed,
    this.secondaryLabel,
    this.onSecondary,
    this.buttonKey,
    this.above,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// What must stay in sight while the rest scrolls.
  final Widget? above;

  /// On the main button alone, for what starts from it.
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final margin = pageMargin(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.ground,
        border: Border(
          top: BorderSide(
            color: HidesContent.of(context) ? c.sunken : c.ground,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            margin,
            12,
            margin,
            12 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (above case final above?) ...[
                above,
                const SizedBox(height: 12),
              ],
              FilledButton(
                key: buttonKey,
                onPressed: onPressed,
                child: Text(label, textAlign: TextAlign.center),
              ),
              if (secondaryLabel case final label?) ...[
                const SizedBox(height: 4),
                TextButton(
                  onPressed: onSecondary,
                  child: Text(label, textAlign: TextAlign.center),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
