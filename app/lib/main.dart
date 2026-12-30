import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/art.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  registerLicences();
  // Not awaited: the first image needs no drawing.
  ArtStore.instance.load();
  runApp(ProviderScope(retry: (_, _) => null, child: const MilegoApp()));
}
