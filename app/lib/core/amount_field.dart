import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'amount_pad.dart' show maxAmount;
import 'layout.dart';
import 'milego_colors.dart';
import 'money.dart';
import 'theme.dart';

/// An amount typed with the phone keyboard. Empty means 0.
class AmountField extends StatefulWidget {
  const AmountField({
    required this.label,
    required this.onChanged,
    this.initial = 0,
    this.autofocus = false,
    this.focusNode,
    this.error,
    this.large = false,
    this.isInset = false,
    super.key,
  });

  final String label;
  final ValueChanged<int> onChanged;
  final int initial;
  final bool autofocus;
  final FocusNode? focusNode;
  final String? error;

  /// For a screen that is about this amount.
  final bool large;

  /// Inside a card.
  final bool isInset;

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
  Widget build(BuildContext context) =>
      widget.large ? _large(context) : _normal(context);

  Widget _field({
    required TextStyle style,
    required InputDecoration decoration,
  }) => TextField(
    controller: _controller,
    focusNode: widget.focusNode,
    autofocus: widget.autofocus,
    keyboardType: TextInputType.number,
    inputFormatters: [_AmountFormatter()],
    style: style,
    decoration: decoration,
    onChanged: (text) => widget.onChanged(_valueOf(text)),
  );

  Widget _normal(BuildContext context) => _field(
    style: context.text.titleMedium!.copyWith(fontWeight: FontWeight.w600),
    decoration: InputDecoration(
      labelText: widget.label,
      error: fieldError(widget.error),
      suffixText: 'F',
      fillColor: widget.isInset ? context.colors.ground : null,
    ),
  );

  Widget _large(BuildContext context) {
    final c = context.colors;
    final style = context.text.displaySmall!;
    final scaler = MediaQuery.textScalerOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final typed = _controller.text;
              final shown = typed.isEmpty ? '0' : typed;
              double widthOf(double size) {
                final painter = TextPainter(
                  text: TextSpan(
                    text: shown,
                    style: style.copyWith(fontSize: size),
                  ),
                  textDirection: TextDirection.ltr,
                )..layout();
                final width = painter.width;
                painter.dispose();
                return width;
              }

              // As large as it can be, on a single line.
              final wanted = style.fontSize! * min(1.5, scaler.scale(10) / 10);
              final room = constraints.maxWidth / (widthOf(wanted) + wanted);
              final size = room < 1 ? wanted * room : wanted;
              final line = size * style.height!;
              return Stack(
                children: [
                  _field(
                    style: style.copyWith(
                      fontSize: size / (scaler.scale(size) / size),
                    ),
                    decoration: InputDecoration(
                      labelText: widget.label,
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      hintText: '0',
                      hintStyle: style.copyWith(
                        fontSize: size / (scaler.scale(size) / size),
                        color: c.softInk,
                      ),
                      filled: false,
                      contentPadding: const EdgeInsets.only(bottom: 4),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                  Positioned(
                    left: widthOf(size) + size * .2,
                    bottom: 4,
                    height: line,
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: Text(
                          'F',
                          textScaler: TextScaler.noScaling,
                          style: style.copyWith(
                            fontSize: size,
                            color: typed.isEmpty ? c.softInk : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (widget.error case final error?) ...[
          const SizedBox(height: 4),
          ErrorLine(style: context.text.bodyMedium, child: Text(error)),
        ],
      ],
    );
  }
}

/// What is wrong with a field: an icon and words.
Widget? fieldError(String? error) => error == null
    ? null
    : Builder(
        builder: (context) => Semantics(
          liveRegion: true,
          child: ErrorLine(style: context.text.bodyMedium, child: Text(error)),
        ),
      );

/// Only says how long a text is when it gets close to its limit.
Widget? quietCounter(
  BuildContext context, {
  required int currentLength,
  required bool isFocused,
  required int? maxLength,
}) => maxLength == null || currentLength < maxLength - 5
    ? null
    : Text(
        '$currentLength/$maxLength',
        style: context.text.bodySmall,
        semanticsLabel: '',
      );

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
