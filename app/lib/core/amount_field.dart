import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'amount_pad.dart' show maxAmount;
import 'money.dart';

/// An amount typed with the phone keyboard. Empty means 0.
class AmountField extends StatefulWidget {
  const AmountField({
    required this.label,
    required this.onChanged,
    this.initial = 0,
    this.autofocus = false,
    this.error,
    super.key,
  });

  final String label;
  final ValueChanged<int> onChanged;
  final int initial;
  final bool autofocus;
  final String? error;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  late final _controller = TextEditingController(
    text: widget.initial == 0 ? '' : _digits(widget.initial),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    autofocus: widget.autofocus,
    keyboardType: TextInputType.number,
    inputFormatters: [_AmountFormatter()],
    style: Theme.of(context).textTheme.titleLarge,
    decoration: InputDecoration(
      labelText: widget.label,
      errorText: widget.error,
      errorMaxLines: 3,
      suffixText: 'F',
      border: const OutlineInputBorder(),
    ),
    onChanged: (text) => widget.onChanged(_valueOf(text)),
  );
}

String _digits(int amount) {
  final text = formatFrancs(amount);
  return text.substring(0, text.length - 2);
}

int _valueOf(String text) =>
    int.tryParse(text.replaceAll(RegExp(r'\D'), '')) ?? 0;

/// Groups digits by thousands while typing.
class _AmountFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final typed = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (typed.isEmpty) return TextEditingValue.empty;
    final amount = int.tryParse(typed);
    if (amount == null || amount > maxAmount) return oldValue;
    final text = _digits(amount);
    // Keep the cursor after the same number of digits, from the end.
    final cursor = newValue.selection.end.clamp(0, newValue.text.length);
    int after = newValue.text
        .substring(cursor)
        .replaceAll(RegExp(r'\D'), '')
        .length;
    var offset = text.length;
    while (after > 0 && offset > 0) {
      offset--;
      if (RegExp(r'\d').hasMatch(text[offset])) after--;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
