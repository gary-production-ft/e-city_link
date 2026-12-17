import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Restrained elevation and soft shadow tokens.
abstract final class AppElevation {
  static const double none = 0;
  static const double card = 1;
  static const double floating = 4;
  static const double modal = 8;

  static List<BoxShadow> softCardShadow({required bool isDark}) {
    if (isDark) {
      return const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ];
    }
    return [
      BoxShadow(
        color: AppColors.deccanCharcoal.withValues(alpha: 0.06),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ];
  }
}
