import 'package:flutter/material.dart';

/// Bershama brand + status palette. Single source of truth (requirement 2.3).
/// Values are verbatim from Figma board `06 Design System`.
///
/// No hard-coded colors are allowed in screens/widgets; use these constants.
abstract final class AppColors {
  // ---- Exact brand palette (Figma) ----
  static const Color navy = Color(0xFF071329);
  static const Color darkBlue = Color(0xFF102B55);
  static const Color primaryBlue = Color(0xFF2457A7);
  static const Color brightBlue = Color(0xFF2878D0);
  static const Color cyan = Color(0xFF36A9E1);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightBackground = Color(0xFFF4F7FB);

  // ---- Semantic helpers ----
  static const Color background = lightBackground;
  static const Color surface = white;
  static const Color onPrimary = white;
  static const Color textPrimary = navy;
  static const Color textSecondary = darkBlue;
  static const Color disabled = Color(0xFFDFE7F0); // matches Figma light stroke
  static const Color onDisabled = Color(0xFF9AA7B8);

  // ---- Order/status colors. Status ALWAYS pairs color with text, never
  // color alone (Figma board 06). ----
  static const Color confirmed = Color(0xFF2457A7);
  static const Color picking = Color(0xFF956219);
  static const Color inTransit = Color(0xFF2878D0);
  static const Color delivered = Color(0xFF197363);
  static const Color exception = Color(0xFFB3494D);
  static const Color pending = Color(0xFF9AA7B8);
}
