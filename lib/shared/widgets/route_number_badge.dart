import 'package:flutter/material.dart';

import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_radius.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// High-contrast, tabular-figure badge for bus route numbers (e.g. "101", "204A").
class RouteNumberBadge extends StatelessWidget {
  const RouteNumberBadge({
    required this.routeNumber,
    this.compact = false,
    this.semanticLabel,
    super.key,
  });

  final String routeNumber;
  final bool compact;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Color bg = isDark ? AppColors.darkPrimary : AppColors.godavariTeal;
    final Color fg = isDark ? AppColors.darkOnPrimary : AppColors.white;

    return Semantics(
      excludeSemantics: true,
      label: semanticLabel ?? 'Route $routeNumber',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? AppSpacing.sm : 12,
            vertical: compact ? AppSpacing.xs : 6,
          ),
          child: Text(
            routeNumber,
            style: AppTypography.tabularNumeric(
              compact
                  ? theme.textTheme.labelLarge
                  : theme.textTheme.titleMedium,
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
