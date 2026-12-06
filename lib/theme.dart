import 'package:material_ui/material_ui.dart';

class AppColors {
  static const maroon = Color(0xFF6D0F1F);
  static const kumkum = Color(0xFFB3122E);
  static const saffron = Color(0xFFFF9F1C);
  static const saffronLight = Color(0xFFFFF1DC);
  static const saffronDark = Color(0xFFB45F06);
  static const leaf = Color(0xFF1F7A4D);
  static const leafLight = Color(0xFFE3F4EA);
  static const cream = Color(0xFFFFFAF3);
  static const avatars = [kumkum, Color(0xFFD9480F), leaf, Color(0xFF7A3E9D), Color(0xFF0B6E8A), Color(0xFFA0522D)];
}

ThemeData buildTheme(Brightness b) {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.kumkum,
    brightness: b,
    primary: b == Brightness.light ? AppColors.kumkum : const Color(0xFFFF6B7F),
    secondary: AppColors.saffron,
    surface: b == Brightness.light ? AppColors.cream : const Color(0xFF211012),
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
  );
}
