/// Spacing scale + layout constants. Values verbatim from Figma board `06`.
/// No hard-coded spacing in screens; use these constants.
abstract final class AppSpacing {
  // Spacing scale (px)
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  // Layout constants (Figma)
  static const double screenInset = 20; // 20 px screen inset
  static const double contentGap = 14; // 14 px content gap
  static const double actionHeight = 48; // 48 px actions
  static const double searchHeight = 44; // 44 px search
  static const double navHeight = 68; // 68 px navigation
}
