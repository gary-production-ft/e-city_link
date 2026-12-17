import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/l10n/l10n_extensions.dart';

/// Graceful offline banner shown when operating on last-known cached data.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color bg = isDark
        ? AppColors.darkWarning.withValues(alpha: 0.22)
        : AppColors.warning.withValues(alpha: 0.22);
    final Color fg =
        isDark ? AppColors.darkWarning : AppColors.warningTextLight;

    return Semantics(
      liveRegion: true,
      label: context.l10n.offlineBannerText,
      child: Material(
        color: bg,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: <Widget>[
                Icon(LucideIcons.wifiOff, size: 16, color: fg),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    context.l10n.offlineBannerText,
                    style: theme.textTheme.labelMedium?.copyWith(color: fg),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
