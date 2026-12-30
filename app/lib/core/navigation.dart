import 'package:material_ui/material_ui.dart';

Future<T?> openScreen<T>(BuildContext context, Widget screen) =>
    Navigator.push<T>(context, MaterialPageRoute(builder: (_) => screen));
