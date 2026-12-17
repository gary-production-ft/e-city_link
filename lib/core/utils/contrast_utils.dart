import 'dart:math' as math;
import 'dart:ui';

/// WCAG 2.1 contrast ratio utilities for verifying text/background pairings.
abstract final class ContrastUtils {
  /// Computes the relative luminance of [color] per WCAG 2.1 (0.0 to 1.0).
  static double relativeLuminance(Color color) {
    final double r = _linearize(color.r);
    final double g = _linearize(color.g);
    final double b = _linearize(color.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  /// Computes the WCAG contrast ratio between [foreground] and [background].
  static double contrastRatio(Color foreground, Color background) {
    final double l1 = relativeLuminance(foreground);
    final double l2 = relativeLuminance(background);
    final double lighter = math.max(l1, l2);
    final double darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Returns true if [foreground] on [background] meets WCAG AA for normal text (>= 4.5).
  static bool meetsWcagAA(Color foreground, Color background) {
    return contrastRatio(foreground, background) >= 4.5;
  }

  /// Returns true if [foreground] on [background] meets WCAG AA for large text (>= 3.0).
  static bool meetsWcagAALarge(Color foreground, Color background) {
    return contrastRatio(foreground, background) >= 3.0;
  }

  static double _linearize(double channel) {
    return channel <= 0.03928
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }
}
