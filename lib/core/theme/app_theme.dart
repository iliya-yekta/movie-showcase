import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData light() => _theme(Brightness.light);
  static ThemeData dark() => _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark ? AppColors.navy : AppColors.nearWhite;
    final surface = isDark ? AppColors.deepTeal : AppColors.white;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.teal,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.deepTeal,
      onPrimaryContainer: AppColors.white,
      secondary: AppColors.orange,
      onSecondary: AppColors.navy,
      secondaryContainer: AppColors.orange,
      onSecondaryContainer: AppColors.navy,
      surface: surface,
      onSurface: isDark ? AppColors.nearWhite : AppColors.navy,
      error: AppColors.orange,
      onError: AppColors.navy,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      canvasColor: surface,
      fontFamily: 'Segoe UI',
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: isDark ? AppColors.nearWhite : AppColors.navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: isDark ? AppColors.teal.withValues(alpha: .28) : AppColors.deepTeal.withValues(alpha: .10)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? AppColors.teal.withValues(alpha: .24) : AppColors.deepTeal.withValues(alpha: .12),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.deepTeal.withValues(alpha: .72) : AppColors.white,
        hintStyle: TextStyle(color: isDark ? AppColors.mutedLight : AppColors.mutedDark),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.teal, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: isDark ? AppColors.deepTeal : AppColors.white,
        indicatorColor: AppColors.teal.withValues(alpha: .30),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? AppColors.orange : (isDark ? AppColors.mutedLight : AppColors.mutedDark),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected) ? AppColors.orange : (isDark ? AppColors.mutedLight : AppColors.mutedDark),
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark ? AppColors.deepTeal : AppColors.white,
        selectedIconTheme: const IconThemeData(color: AppColors.orange),
        unselectedIconTheme: IconThemeData(color: isDark ? AppColors.mutedLight : AppColors.mutedDark),
        selectedLabelTextStyle: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.w700),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: AppColors.navy,
          minimumSize: const Size(44, 48),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.teal,
          minimumSize: const Size(44, 48),
          side: const BorderSide(color: AppColors.teal),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: isDark ? AppColors.deepTeal : AppColors.white,
        selectedColor: AppColors.teal,
        side: BorderSide(color: isDark ? AppColors.teal : AppColors.deepTeal.withValues(alpha: .18)),
        labelStyle: TextStyle(color: isDark ? AppColors.nearWhite : AppColors.navy, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.deepTeal,
        contentTextStyle: const TextStyle(color: AppColors.white),
        actionTextColor: AppColors.orange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
