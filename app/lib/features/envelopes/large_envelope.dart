import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/envelope_paper.dart';
import '../../core/layout.dart';
import '../../core/theme.dart';

/// One pocket as wide as the screen, with what there is to know about it.
class LargeEnvelope extends StatelessWidget {
  const LargeEnvelope({
    required this.art,
    required this.label,
    required this.amount,
    required this.children,
    this.isEmpty = false,
    super.key,
  });

  final Art art;
  final Widget label;
  final String amount;
  final bool isEmpty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => EnvelopePaper(
      art: art,
      width: constraints.maxWidth,
      top: 76,
      objectSize: 120,
      isEmpty: isEmpty,
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DefaultTextStyle.merge(style: context.text.bodyMedium, child: label),
          BigText(child: Text(amount, style: context.text.displaySmall)),
          const SizedBox(height: 6),
          DefaultTextStyle.merge(
            style: context.text.bodyLarge,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    ),
  );
}
