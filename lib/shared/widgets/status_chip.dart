import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_radius.dart';
import '../../core/design_system/app_spacing.dart';

/// Semantic transit status variants using functional colors strictly for status.
enum TransitStatus { success, warning, alert }

/// Accessible status chip with WCAG AA compliant light & dark color pairings.
class StatusChip extends StatelessWidget {
  const StatusChip({
    required this.label,
    required this.status,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final TransitStatus status;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final _StatusPalette palette = _paletteFor(status, isDark: isDark);

    return Semantics(
      label: semanticLabel ?? label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: AppRadius.chipBorder,
          border: Border.all(color: palette.border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(palette.icon, size: 14, color: palette.foreground),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: palette.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _StatusPalette _paletteFor(TransitStatus status, {required bool isDark}) {
    switch (status) {
      case TransitStatus.success:
        return _StatusPalette(
          background: (isDark ? AppColors.darkSuccess : AppColors.success)
              .withValues(alpha: isDark ? 0.18 : 0.12),
          border: (isDark ? AppColors.darkSuccess : AppColors.success)
              .withValues(alpha: 0.45),
          foreground: isDark ? AppColors.darkSuccess : AppColors.successTextLight,
          icon: LucideIcons.checkCircle2,
        );
      case TransitStatus.warning:
        return _StatusPalette(
          background: (isDark ? AppColors.darkWarning : AppColors.warning)
              .withValues(alpha: isDark ? 0.20 : 0.16),
          border: (isDark ? AppColors.darkWarning : AppColors.warning)
              .withValues(alpha: 0.55),
          foreground: isDark ? AppColors.darkWarning : AppColors.warningTextLight,
          icon: LucideIcons.clock,
        );
      case TransitStatus.alert:
        return _StatusPalette(
          background: (isDark ? AppColors.darkAlert : AppColors.alert)
              .withValues(alpha: isDark ? 0.20 : 0.12),
          border: (isDark ? AppColors.darkAlert : AppColors.alert)
              .withValues(alpha: 0.45),
          foreground: isDark ? AppColors.darkAlert : AppColors.alertTextLight,
          icon: LucideIcons.alertTriangle,
        );
    }
  }
}

class _StatusPalette {
  const _StatusPalette({
    required this.background,
    required this.border,
    required this.foreground,
    required this.icon,
  });

  final Color background;
  final Color border;
  final Color foreground;
  final IconData icon;
}
