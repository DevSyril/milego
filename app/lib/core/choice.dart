import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'motion.dart';

/// One answer among several.
class Choice extends StatelessWidget {
  const Choice(
    this.label, {
    required this.isSelected,
    required this.onTap,
    this.art,
    super.key,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Art? art;

  @override
  Widget build(BuildContext context) {
    // Goes to the next line rather than being cut.
    final text = Text(label, maxLines: 4, softWrap: true);
    return ChoiceChip(
      selected: isSelected,
      onSelected: (_) {
        Touch.select();
        onTap();
      },
      label: switch (art) {
        null => text,
        final art => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ArtImage(art, size: 26),
            const SizedBox(width: 8),
            Flexible(child: text),
          ],
        ),
      },
    );
  }
}
