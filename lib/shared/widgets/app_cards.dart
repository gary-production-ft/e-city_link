import 'package:flutter/material.dart';

import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_elevation.dart';
import '../../core/design_system/app_radius.dart';
import '../../core/design_system/app_spacing.dart';

/// Standard surface card using Godavari Modern radius and soft shadow.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.cardPadding),
    this.onTap,
    this.semanticLabel,
    this.borderRadius = AppRadius.cardBorder,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Widget content = Padding(
      padding: padding,
      child: child,
    );

    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: borderRadius,
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.7),
          ),
          boxShadow: AppElevation.softCardShadow(isDark: isDark),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: onTap != null
              ? InkWell(
                  onTap: onTap,
                  borderRadius: borderRadius,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.touchTargetMin,
                    ),
                    child: content,
                  ),
                )
              : content,
        ),
      ),
    );
  }
}

/// Informational callout card with high-contrast text on tinted brand surface.
class InfoCard extends StatelessWidget {
  const InfoCard({
    required this.title,
    required this.message,
    this.icon,
    this.semanticLabel,
    super.key,
  });

  final String title;
  final String message;
  final IconData? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Color background = isDark
        ? AppColors.forestCanopy
        : AppColors.sahyadriMist.withValues(alpha: 0.35);
    final Color borderColor = isDark
        ? AppColors.darkBorder
        : AppColors.sahyadriMist;
    final Color iconColor = theme.colorScheme.primary;

    return Semantics(
      container: true,
      label: semanticLabel ?? '$title. $message',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(color: borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
