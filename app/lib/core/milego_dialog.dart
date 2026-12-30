import 'package:material_ui/material_ui.dart';

import 'layout.dart';

/// A question over the screen. Its buttons go one below the other when they do
/// not fit side by side.
class MilegoDialog extends StatelessWidget {
  const MilegoDialog({
    required this.title,
    required this.content,
    required this.actions,
    super.key,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: LimitedTextScale(child: Text(title)),
    content: content,
    actions: actions,
    actionsOverflowButtonSpacing: 8,
    actionsOverflowAlignment: OverflowBarAlignment.center,
  );
}
