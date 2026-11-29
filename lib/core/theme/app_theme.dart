import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_shadows.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Light + dark [ThemeData]. Palette & typography defined ONCE (requirement
/// 2.3). Screens must not hard-code colors or font sizes. B.3 light/dark.
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final Color background = isDark
        ? AppColors.darkBlue
        : AppColors.lightBackground;
    final Color surface = isDark ? AppColors.navy : AppColors.white;
    final Color onSurface = isDark ? AppColors.white : AppColors.navy;

    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.primaryBlue,
      onPrimary: AppColors.white,
      secondary: AppColors.brightBlue,
      onSecondary: AppColors.white,
      tertiary: AppColors.cyan,
      onTertiary: AppColors.navy,
      error: AppColors.exception,
      onError: AppColors.white,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: isDark ? AppColors.darkBlue : AppColors.disabled,
      outline: isDark ? AppColors.darkBlue : AppColors.disabled,
      outlineVariant: isDark ? AppColors.darkBlue : AppColors.disabled,
    );

    final TextTheme textTheme = AppTypography.textTheme(color: onSurface);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: AppTypography.fontFamily,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        shadowColor: AppColors.navy,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.disabled,
          disabledForegroundColor: AppColors.onDisabled,
          minimumSize: const Size.fromHeight(AppSpacing.actionHeight),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          shadowColor: AppColors.navy,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryBlue,
          minimumSize: const Size.fromHeight(AppSpacing.actionHeight),
          textStyle: textTheme.labelLarge,
          side: const BorderSide(color: AppColors.primaryBlue),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.disabled),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.disabled),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.brightBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.exception),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.exception, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: AppColors.primaryBlue,
        labelStyle: textTheme.labelMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: AppColors.disabled),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.disabled, space: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.navy,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      // Level 1 elevation reference (used by reusable widgets).
      extensions: <ThemeExtension<dynamic>>[
        const _BershamaElevation(level1: AppShadows.level1),
      ],
    );
  }
}

/// Exposes Level-1 shadow via theme extension (no hard-coded shadows in UI).
@immutable
class _BershamaElevation extends ThemeExtension<_BershamaElevation> {
  const _BershamaElevation({required this.level1});
  final List<BoxShadow> level1;

  @override
  _BershamaElevation copyWith({List<BoxShadow>? level1}) =>
      _BershamaElevation(level1: level1 ?? this.level1);

  @override
  _BershamaElevation lerp(
    ThemeExtension<_BershamaElevation>? other,
    double t,
  ) => this;
}
