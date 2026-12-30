import 'package:material_ui/material_ui.dart';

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
    final style = Theme.of(context).textTheme.headlineSmall;
    Widget key(Widget child, VoidCallback onTap) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 50),
              child: Center(heightFactor: 1, child: child),
            ),
          ),
        ),
      ),
    );
    Widget digits(String d) => key(Text(d, style: style), () => _append(d));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in ['123', '456', '789'])
          Row(children: [for (final d in row.split('')) digits(d)]),
        Row(
          children: [
            digits('000'),
            digits('0'),
            key(
              const Icon(
                Icons.backspace_outlined,
                semanticLabel: 'Effacer un chiffre',
              ),
              () => onChanged(value ~/ 10),
            ),
          ],
        ),
      ],
    );
  }
}
