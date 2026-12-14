import 'package:flutter/material.dart';

/// Palette
/// Neutral dark base, light green is the accent.
///
/// #090909 background
/// #141414 surface (cards, nav bar, text fields)
/// #1E1E1E surfaceHigh (things on top of cards, snackbar)
/// #8BBB92 mint  -> main accent (buttons, selected icons, highlights)
/// #2A835F green -> second accent (small things, badges)
class AppColors {
  // Neutrals
  static const background = Color(0xFF090909);
  static const surface = Color(0xFF141414);
  static const surfaceHigh = Color(0xFF1E1E1E);
  static const outline = Color(0xFF3A3A3A);
  static const outlineSoft = Color(0xFF262626);

  // Text
  static const text = Color(0xFFEDEDED);
  static const textDim = Color(0xFF9E9E9E);

  // Accents
  static const mint = Color(0xFF8BBB92);
  static const green = Color(0xFF2A835F);

  // Dark green tint, used for the selected indicator in the nav bar
  // and for containers that should feel "accent" but not bright.
  // Not in the palette, it is mint mixed into the dark background.
  static const mintContainer = Color(0xFF1F3326);
}

class AppTheme {
  static const _scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.mint,
    onPrimary: AppColors.background,
    primaryContainer: AppColors.mintContainer,
    onPrimaryContainer: AppColors.mint,
    secondary: AppColors.green,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.mintContainer,
    onSecondaryContainer: AppColors.text,
    error: Color(0xFFFF8A80),
    onError: AppColors.background,
    surface: AppColors.background,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textDim,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineSoft,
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
        indicatorColor: AppColors.mintContainer,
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

      dividerColor: AppColors.outlineSoft,
    );
  }
}
