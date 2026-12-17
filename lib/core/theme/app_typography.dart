import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography hierarchy for Nashik Transit ("Godavari Modern").
///
/// Primary Latin typeface: Inter.
/// Automatic Devanagari fallback: Noto Sans Devanagari, with generous line
/// heights (1.35-1.50) so Marathi and Hindi matras/ascenders never clip.
abstract final class AppTypography {
  static const List<String> _devanagariFallback = <String>[
    'Noto Sans Devanagari',
    'sans-serif',
  ];

  static TextTheme buildTextTheme({
    required Color primaryText,
    required Color secondaryText,
    bool useGoogleFonts = true,
  }) {
    final String? notoFamily = useGoogleFonts
        ? GoogleFonts.notoSansDevanagari().fontFamily
        : null;
    final List<String> fallbacks = <String>[
      if (notoFamily != null) notoFamily,
      ..._devanagariFallback,
    ];

    TextStyle style({
      required double fontSize,
      required FontWeight fontWeight,
      required double height,
      double letterSpacing = 0,
      Color? color,
      List<FontFeature>? fontFeatures,
    }) {
      if (!useGoogleFonts) {
        return TextStyle(
          fontFamily: 'Inter',
          fontSize: fontSize,
          fontWeight: fontWeight,
          height: height,
          letterSpacing: letterSpacing,
          color: color ?? primaryText,
          fontFamilyFallback: fallbacks,
          fontFeatures: fontFeatures,
        );
      }
      return GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? primaryText,
      ).copyWith(
        fontFamilyFallback: fallbacks,
        fontFeatures: fontFeatures,
      );
    }

    return TextTheme(
      // Display: Bold
      displayLarge: style(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.30,
        letterSpacing: -0.5,
      ),
      displayMedium: style(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.32,
        letterSpacing: -0.3,
      ),
      // Headings: Semibold
      headlineLarge: style(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: -0.2,
      ),
      headlineMedium: style(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.38,
      ),
      titleLarge: style(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.40,
      ),
      titleMedium: style(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.42,
      ),
      // Body: Regular
      bodyLarge: style(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.50,
      ),
      bodyMedium: style(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.48,
        color: secondaryText,
      ),
      bodySmall: style(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: secondaryText,
      ),
      // Supporting / Navigation: Medium
      labelLarge: style(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.35,
        letterSpacing: 0.1,
      ),
      labelMedium: style(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        letterSpacing: 0.2,
      ),
      labelSmall: style(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.35,
        letterSpacing: 0.3,
        color: secondaryText,
      ),
    );
  }

  /// Tabular-figure style for bus timings, route numbers, and fares.
  static TextStyle tabularNumeric(
    TextStyle? base, {
    FontWeight fontWeight = FontWeight.w600,
    double? fontSize,
    Color? color,
  }) {
    return (base ?? const TextStyle()).copyWith(
      fontWeight: fontWeight,
      fontSize: fontSize,
      color: color,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }
}
