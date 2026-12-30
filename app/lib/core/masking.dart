import 'package:material_ui/material_ui.dart';

final _amount = RegExp('-?\\d{1,3}(?:\u202F\\d{3})*\u202FF');

/// Hides every amount written by `formatFrancs`.
String maskAmounts(String text) => text.replaceAll(_amount, '•••');

/// Whether the amounts below are hidden.
class AmountMask extends InheritedWidget {
  const AmountMask({required this.isOn, required super.child, super.key});

  final bool isOn;

  static bool isOnIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AmountMask>()?.isOn ?? false;

  @override
  bool updateShouldNotify(AmountMask old) => old.isOn != isOn;
}

/// A text that may hold amounts, hidden below an [AmountMask].
class AmountText extends StatelessWidget {
  const AmountText(this.data, {this.style, super.key});

  final String data;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => AmountMask.isOnIn(context)
      ? Text(
          maskAmounts(data),
          style: style,
          semanticsLabel: data.replaceAll(_amount, 'montant masqué'),
        )
      : Text(data, style: style);
}
