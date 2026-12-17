import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/l10n/l10n_extensions.dart';
import '../../core/theme/app_typography.dart';

/// Displays bus arrival ETA using tabular figures, with live vs scheduled states.
class ETAIndicator extends StatelessWidget {
  const ETAIndicator({
    required this.minutes,
    this.isLive = true,
    this.routeNumber,
    this.semanticLabel,
    super.key,
  });

  final int minutes;
  final bool isLive;
  final String? routeNumber;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final AppLocalizations l10n = context.l10n;

    final Color liveColor = isDark
        ? AppColors.darkSuccess
        : AppColors.successTextLight;
    final Color scheduledColor = theme.colorScheme.onSurfaceVariant;
    final Color indicatorColor = isLive ? liveColor : scheduledColor;
    final String etaText = l10n.etaMinutes(minutes);
    final String modeText = isLive ? l10n.etaLive : l10n.etaScheduled;
    final String accessibleLabel = semanticLabel ??
        (routeNumber != null
            ? 'Route $routeNumber, arriving in $etaText, $modeText'
            : 'Arriving in $etaText, $modeText');

    return Semantics(
      excludeSemantics: true,
      label: accessibleLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (isLive) ...<Widget>[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: indicatorColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
              ] else ...<Widget>[
                Icon(LucideIcons.clock, size: 14, color: indicatorColor),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                etaText,
                style: AppTypography.tabularNumeric(
                  theme.textTheme.titleMedium,
                  color: isLive
                      ? indicatorColor
                      : theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            modeText,
            style: theme.textTheme.labelSmall?.copyWith(
              color: indicatorColor,
            ),
          ),
        ],
      ),
    );
  }
}
