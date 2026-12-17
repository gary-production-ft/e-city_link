import 'package:flutter/material.dart';

/// Nashik Transit ("Godavari Modern") color tokens.
///
/// Functional colors ([success], [warning], [alert]) are reserved strictly for
/// status communication, never for decorative accents.
///
/// Contrast notes (WCAG AA >= 4.5:1 for normal text):
/// - [vineyardOchre] (#D6A36A) and [sahyadriMist] (#A7C9BD) fail AA contrast on
///   [riverstoneCream] (#F5F3EC) and [white] (#FFFFFF) and MUST NOT be used as
///   text colors on light backgrounds.
/// - For warning/alert text on light surfaces, use [warningTextLight] and
///   [alertTextLight], which meet WCAG AA.
/// - On dark surfaces ([darkBackground], [darkSurface]), [sahyadriMist] meets
///   WCAG AA (>7:1) and is safe for secondary text.
abstract final class AppColors {
  // Brand Palette (Single Source of Truth)
  static const Color godavariTeal = Color(0xFF126B68);
  static const Color sahyadriMist = Color(0xFFA7C9BD);
  static const Color forestCanopy = Color(0xFF253E35);
  static const Color vineyardOchre = Color(0xFFD6A36A);
  static const Color riverstoneCream = Color(0xFFF5F3EC);
  static const Color deccanCharcoal = Color(0xFF26332F);
  static const Color white = Color(0xFFFFFFFF);

  // Functional Status Colors
  static const Color success = Color(0xFF287D52);
  static const Color warning = Color(0xFFD69B39);
  static const Color alert = Color(0xFFBC4842);

  // Light Theme Derived Semantic Tokens
  static const Color lightBackground = riverstoneCream;
  static const Color lightSurface = white;
  static const Color lightSurfaceVariant = Color(0xFFECE9DF);
  static const Color lightTextPrimary = deccanCharcoal;
  static const Color lightTextSecondary = Color(0xFF4E5E58);
  static const Color lightBorder = Color(0xFFD5D1C5);
  static const Color lightPrimaryPressed = Color(0xFF0E5452);

  // Compliant text variants for functional status on light backgrounds
  static const Color successTextLight = Color(0xFF1F6341);
  static const Color warningTextLight = Color(0xFF8A5D12);
  static const Color alertTextLight = Color(0xFFA33630);

  // Dark Theme Palette (derived from Forest Canopy & Godavari Teal)
  static const Color darkBackground = Color(0xFF13201C);
  static const Color darkSurface = Color(0xFF1B2E28);
  static const Color darkSurfaceElevated = forestCanopy;
  static const Color darkPrimary = Color(0xFF4BB5AE);
  static const Color darkOnPrimary = Color(0xFF0D1815);
  static const Color darkTextPrimary = riverstoneCream;
  static const Color darkTextSecondary = sahyadriMist;
  static const Color darkBorder = Color(0xFF314D43);

  // Dark Theme Functional Status Variants (WCAG AA on darkSurface)
  static const Color darkSuccess = Color(0xFF4EBA82);
  static const Color darkWarning = Color(0xFFE4B45E);
  static const Color darkAlert = Color(0xFFE5736D);
}
