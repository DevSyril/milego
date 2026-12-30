import 'package:material_ui/material_ui.dart';

import '../../core/amount_field.dart';
import '../../core/milego_icons.dart';
import '../../core/theme.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.label,
    required this.onChanged,
    this.error,
    super.key,
  });

  final String label;
  final ValueChanged<String> onChanged;
  final String? error;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) => TextField(
    obscureText: !_isVisible,
    autocorrect: false,
    enableSuggestions: false,
    style: context.text.titleMedium,
    decoration: InputDecoration(
      labelText: widget.label,
      error: fieldError(widget.error),
      suffixIcon: IconButton(
        tooltip: _isVisible ? 'Cacher' : 'Afficher',
        icon: Icon(_isVisible ? MilegoIcons.eyeOff : MilegoIcons.eye, size: 22),
        onPressed: () => setState(() => _isVisible = !_isVisible),
      ),
    ),
    onChanged: widget.onChanged,
  );
}
