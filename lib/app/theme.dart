import 'package:flutter/material.dart';

/// Palette
/// #092328 darkest  -> background
/// #12544F dark teal -> containers, selected things
/// #2A835F green    -> secondary
/// #8BBB92 light    -> primary (buttons, icons, highlights)
class AppColors {
  static const background = Color(0xFF092328);
  static const deepTeal = Color(0xFF12544F);
  static const green = Color(0xFF2A835F);
  static const mint = Color(0xFF8BBB92);

  // Not in the palette, made by me so cards can be seen on the background.
  // It is just a bit lighter than the background.
  static const surface = Color(0xFF0E3036);
  static const surfaceHigh = Color(0xFF143B41);

  // Text: almost white with a tiny green tint, easier on the eyes than pure white
  static const text = Color(0xFFE3F0E6);
  static const textDim = Color(0xFFA6BFB0);
}

class AppTheme {
  static const _scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.mint,
    onPrimary: AppColors.background,
    primaryContainer: AppColors.deepTeal,
    onPrimaryContainer: AppColors.text,
    secondary: AppColors.green,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.deepTeal,
    onSecondaryContainer: AppColors.text,
    error: Color(0xFFFF8A80),
    onError: AppColors.background,
    surface: AppColors.background,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textDim,
    outline: Color(0xFF4F7F73),
    outlineVariant: Color(0xFF1F4A4A),
    surfaceContainerLowest: AppColors.background,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surfaceHigh,
    surfaceContainerHighest: AppColors.surfaceHigh,
  );

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _scheme,
      scaffoldBackgroundColor: AppColors.background,

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.deepTeal,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.mint : AppColors.textDim,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            color: selected ? AppColors.mint : AppColors.textDim,
          );
        }),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.mint,
        foregroundColor: AppColors.background,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.mint, width: 1.5),
        ),
        labelStyle: const TextStyle(color: AppColors.textDim),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceHigh,
        contentTextStyle: const TextStyle(color: AppColors.text),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      dividerColor: AppColors.deepTeal,
    );
  }
}
