import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milego/core/art.dart';

/// Tests measure the real letters and draw the real objects: the default test
/// font is twice as wide as Outfit.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (family, files) in const [
    (
      'Outfit',
      ['Outfit-Regular', 'Outfit-Medium', 'Outfit-SemiBold', 'Outfit-Bold'],
    ),
    ('MilegoIcons', ['MilegoIcons']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
  await ArtStore.instance.load();
  await testMain();
}
