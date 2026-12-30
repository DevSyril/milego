import 'package:material_ui/material_ui.dart';

/// Also removes the current message: it would cover the new screen.
Future<T?> openScreen<T>(BuildContext context, Widget screen) {
  ScaffoldMessenger.of(context).removeCurrentSnackBar();
  return Navigator.push<T>(context, MaterialPageRoute(builder: (_) => screen));
}
