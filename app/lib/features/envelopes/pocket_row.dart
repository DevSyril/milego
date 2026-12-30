import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/layout.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';

/// An envelope or a reserve in a list.
class PocketRow extends StatelessWidget {
  const PocketRow({
    required this.art,
    required this.name,
    required this.onTap,
    this.value,
    this.below,
    this.trailing,
    super.key,
  });

  final Art art;
  final String name;
  final VoidCallback onTap;

  /// Next to the name, or below when there is no room.
  final Widget? value;
  final Widget? below;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isLarge = isLargeText(context);
    final names = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(name, style: context.text.labelLarge),
            if (value case final value?)
              FittedBox(fit: BoxFit.scaleDown, child: value),
          ],
        ),
        ?below,
      ],
    );
    final object = ArtImage(art, size: 46);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Pressable(
        onTap: onTap,
        radius: Radii.button,
        child: Panel(
          radius: Radii.button,
          padding: const EdgeInsets.fromLTRB(12, 10, 0, 10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(
              children: [
                if (!isLarge) ...[object, const SizedBox(width: 12)],
                Expanded(
                  child: isLarge
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [object, const SizedBox(height: 4), names],
                        )
                      : names,
                ),
                trailing ?? const SizedBox(width: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
