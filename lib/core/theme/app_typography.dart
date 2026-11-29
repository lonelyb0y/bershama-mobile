import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Inter type scale. Verbatim from Figma board `06`. Single source (2.3).
///
/// 32 Display/700 · 24 Hero lead/700 · 22 Screen title/600 · 16 Section
/// heading/600 · 14 Body & action/400-600 · 12 Data & metadata/400-600 ·
/// 10 Caption & status/500-600. Line height 140%. Sentence case.
/// Use 10 px only for metadata; 14 px for main body. No hard-coded font sizes.
abstract final class AppTypography {
  static const String fontFamily = 'Inter';
  static const double lineHeight = 1.4;

  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: lineHeight,
    color: AppColors.navy,
  );

  static const TextStyle heroLead = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: lineHeight,
    color: AppColors.navy,
  );

  static const TextStyle screenTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: lineHeight,
    color: AppColors.navy,
  );

  static const TextStyle sectionHeading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: lineHeight,
    color: AppColors.navy,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: lineHeight,
    color: AppColors.navy,
  );

  static const TextStyle bodyAction = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: lineHeight,
    color: AppColors.navy,
  );

  static const TextStyle data = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: lineHeight,
    color: AppColors.navy,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: lineHeight,
    color: AppColors.darkBlue,
  );

  /// Build the Material [TextTheme]; font sizes are defined once here.
  static TextTheme textTheme({Color color = AppColors.navy}) {
    TextStyle s(TextStyle base) => base.copyWith(color: color);
    return TextTheme(
      displayLarge: s(display),
      displayMedium: s(heroLead),
      titleLarge: s(screenTitle), // 22 screen title
      titleMedium: s(sectionHeading), // 16 section heading
      titleSmall: s(sectionHeading.copyWith(fontSize: 14)),
      bodyLarge: s(body.copyWith(fontSize: 16)),
      bodyMedium: s(body), // 14 main body
      bodySmall: s(data), // 12 data/metadata
      labelLarge: s(bodyAction), // 14 action
      labelMedium: s(caption.copyWith(fontSize: 12)),
      labelSmall: s(caption), // 10 caption/status
    );
  }
}
