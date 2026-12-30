import 'package:material_ui/material_ui.dart';

/// The main action of a screen, always visible above the keyboard.
class BottomAction extends StatelessWidget {
  const BottomAction({
    required this.label,
    required this.onPressed,
    this.secondaryLabel,
    this.onSecondary,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        12 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(onPressed: onPressed, child: Text(label)),
          if (secondaryLabel != null)
            TextButton(onPressed: onSecondary, child: Text(secondaryLabel!)),
        ],
      ),
    ),
  );
}
