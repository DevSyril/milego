import 'package:material_ui/material_ui.dart';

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
    decoration: InputDecoration(
      labelText: widget.label,
      errorText: widget.error,
      errorMaxLines: 3,
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        tooltip: _isVisible ? 'Cacher' : 'Afficher',
        icon: Icon(_isVisible ? Icons.visibility_off : Icons.visibility),
        onPressed: () => setState(() => _isVisible = !_isVisible),
      ),
    ),
    onChanged: widget.onChanged,
  );
}
