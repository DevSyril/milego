import 'package:material_ui/material_ui.dart';

import 'layout.dart';
import 'milego_colors.dart';
import 'milego_icons.dart';
import 'motion.dart';
import 'theme.dart';

const maxAmount = 999999999;

/// Digits only: the phone keyboard never hides the envelopes.
class AmountPad extends StatelessWidget {
  const AmountPad({required this.value, required this.onChanged, super.key});

  final int value;
  final ValueChanged<int> onChanged;

  void _append(String digits) {
    final next = int.parse('$value$digits');
    if (next <= maxAmount && next != value) onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final style = context.moreText.digit;
    final isShort = MediaQuery.sizeOf(context).height < 700;
    Widget key(Widget child, VoidCallback onTap) => Expanded(
      child: InkWell(
        onTap: () {
          Touch.select();
          onTap();
        },
        borderRadius: BorderRadius.circular(Radii.button),
        splashFactory: NoSplash.splashFactory,
        highlightColor: context.colors.sunken,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: isShort ? 50 : 62),
          child: Center(heightFactor: 1, child: child),
        ),
      ),
    );
    Widget digits(String d) => key(Text(d, style: style), () => _append(d));

    // The envelopes above need the room.
    return LimitedTextScale(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          for (final row in ['123', '456', '789'])
            Row(
              spacing: 4,
              children: [for (final d in row.split('')) digits(d)],
            ),
          Row(
            spacing: 4,
            children: [
              digits('000'),
              digits('0'),
              key(
                const Icon(
                  MilegoIcons.delete,
                  size: 26,
                  semanticLabel: 'Effacer un chiffre',
                ),
                () => onChanged(value ~/ 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
