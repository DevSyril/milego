import 'package:material_ui/material_ui.dart';

const _seed = Color(0xFF0B6B4F);

ThemeData buildTheme(Brightness brightness) {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
  );
  // Digits share one width, so amounts line up and do not jump.
  const figures = [FontFeature.tabularFigures()];
  TextStyle? t(TextStyle? s) => s?.copyWith(fontFeatures: figures);
  final text = base.textTheme;
  return base.copyWith(
    textTheme: text.copyWith(
      displaySmall: t(text.displaySmall)?.copyWith(fontWeight: FontWeight.w600),
      headlineSmall: t(text.headlineSmall),
      titleLarge: t(text.titleLarge),
      titleMedium: t(text.titleMedium),
      bodyLarge: t(text.bodyLarge),
      bodyMedium: t(text.bodyMedium),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 52)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(64, 52)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
