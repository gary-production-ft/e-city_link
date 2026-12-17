import 'package:flutter/material.dart';

import '../design_system/app_colors.dart';
import '../design_system/app_elevation.dart';
import '../design_system/app_radius.dart';
import '../design_system/app_spacing.dart';
import 'app_typography.dart';

/// Material 3 light and dark themes for Nashik Transit ("Godavari Modern").
abstract final class AppTheme {
  static ThemeData light({
    bool highContrast = false,
    bool useGoogleFonts = true,
  }) {
    const ColorScheme colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.godavariTeal,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.sahyadriMist,
      onPrimaryContainer: AppColors.forestCanopy,
      secondary: AppColors.forestCanopy,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.lightSurfaceVariant,
      onSecondaryContainer: AppColors.deccanCharcoal,
      tertiary: AppColors.vineyardOchre,
      onTertiary: AppColors.deccanCharcoal,
      error: AppColors.alert,
      onError: AppColors.white,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightTextPrimary,
      onSurfaceVariant: AppColors.lightTextSecondary,
      outline: AppColors.lightBorder,
      outlineVariant: AppColors.lightSurfaceVariant,
    );

    final TextTheme textTheme = AppTypography.buildTextTheme(
      primaryText: AppColors.lightTextPrimary,
      secondaryText: AppColors.lightTextSecondary,
      useGoogleFonts: useGoogleFonts,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.lightBackground,
      cardColor: AppColors.lightSurface,
      borderColor:
          highContrast ? AppColors.deccanCharcoal : AppColors.lightBorder,
      navBackgroundColor: AppColors.lightSurface,
      navIndicatorColor: AppColors.sahyadriMist.withValues(alpha: 0.45),
    );
  }

  static ThemeData dark({
    bool highContrast = false,
    bool useGoogleFonts = true,
  }) {
    const ColorScheme colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkOnPrimary,
      primaryContainer: AppColors.godavariTeal,
      onPrimaryContainer: AppColors.white,
      secondary: AppColors.sahyadriMist,
      onSecondary: AppColors.darkOnPrimary,
      secondaryContainer: AppColors.forestCanopy,
      onSecondaryContainer: AppColors.riverstoneCream,
      tertiary: AppColors.vineyardOchre,
      onTertiary: AppColors.deccanCharcoal,
      error: AppColors.darkAlert,
      onError: AppColors.darkOnPrimary,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkTextPrimary,
      onSurfaceVariant: AppColors.darkTextSecondary,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.forestCanopy,
    );

    final TextTheme textTheme = AppTypography.buildTextTheme(
      primaryText: AppColors.darkTextPrimary,
      secondaryText: AppColors.darkTextSecondary,
      useGoogleFonts: useGoogleFonts,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      cardColor: AppColors.darkSurface,
      borderColor:
          highContrast ? AppColors.sahyadriMist : AppColors.darkBorder,
      navBackgroundColor: AppColors.darkSurface,
      navIndicatorColor: AppColors.godavariTeal.withValues(alpha: 0.55),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required Color scaffoldBackgroundColor,
    required Color cardColor,
    required Color borderColor,
    required Color navBackgroundColor,
    required Color navIndicatorColor,
  }) {
    final OutlineInputBorder baseBorder = OutlineInputBorder(
      borderRadius: AppRadius.buttonBorder,
      borderSide: BorderSide(color: borderColor),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackgroundColor,
        foregroundColor: colorScheme.onSurface,
        elevation: AppElevation.none,
        scrolledUnderElevation: AppElevation.none,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: AppElevation.none,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: BorderSide(color: borderColor.withValues(alpha: 0.7)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: baseBorder,
        enabledBorder: baseBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonBorder,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonBorder,
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonBorder,
          borderSide: BorderSide(color: colorScheme.error, width: 1.8),
        ),
        labelStyle: textTheme.bodyMedium,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.touchTargetMin),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonBorder,
          ),
          elevation: AppElevation.none,
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.touchTargetMin),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonBorder,
          ),
          side: BorderSide(color: colorScheme.primary, width: 1.5),
          foregroundColor: colorScheme.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(
            AppSpacing.touchTargetMin,
            AppSpacing.touchTargetMin,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonBorder,
          ),
          foregroundColor: colorScheme.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBackgroundColor,
        indicatorColor: navIndicatorColor,
        elevation: AppElevation.none,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          final bool selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
            size: 24,
          );
        }),
      ),
    );
  }
}
