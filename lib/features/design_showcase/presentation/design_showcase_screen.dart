import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/design_system/app_colors.dart';
import '../../../core/design_system/app_radius.dart';
import '../../../core/design_system/app_spacing.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../shared/widgets/widgets.dart';

/// Dev-only Design System Showcase displaying all Godavari Modern tokens and
/// reusable components in both light and dark modes.
class DesignShowcaseScreen extends ConsumerStatefulWidget {
  const DesignShowcaseScreen({super.key});

  @override
  ConsumerState<DesignShowcaseScreen> createState() =>
      _DesignShowcaseScreenState();
}

class _DesignShowcaseScreenState extends ConsumerState<DesignShowcaseScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final AppLocalizations l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.actionOpenShowcase),
        actions: <Widget>[
          IconButton(
            tooltip: isDark ? l10n.themeLight : l10n.themeDark,
            icon: Icon(isDark ? LucideIcons.sun : LucideIcons.moon),
            onPressed: () => ref
                .read(themeModeProvider.notifier)
                .toggleLightDark(theme.brightness),
          ),
          PopupMenuButton<Locale>(
            tooltip: l10n.languageTitle,
            icon: const Icon(LucideIcons.languages),
            onSelected: (locale) =>
                ref.read(localeProvider.notifier).setLocale(locale),
            itemBuilder: (context) => <PopupMenuEntry<Locale>>[
              PopupMenuItem<Locale>(
                value: AppLocales.en,
                child: Text(l10n.languageEnglish),
              ),
              PopupMenuItem<Locale>(
                value: AppLocales.mr,
                child: Text(l10n.languageMarathi),
              ),
              PopupMenuItem<Locale>(
                value: AppLocales.hi,
                child: Text(l10n.languageHindi),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: <Widget>[
          // 1. Brand Logo
          const SectionHeader(title: 'Brand Mark'),
          const SizedBox(height: AppSpacing.sm),
          const AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                BrandLogo(size: 24),
                BrandLogo(size: 40),
                BrandLogo(showWordmark: true),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 2. Color Tokens
          const SectionHeader(title: 'Color Palette'),
          const SizedBox(height: AppSpacing.sm),
          const AppCard(
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                _ColorSwatchTile('Godavari Teal', '#126B68', AppColors.godavariTeal),
                _ColorSwatchTile('Sahyadri Mist', '#A7C9BD', AppColors.sahyadriMist),
                _ColorSwatchTile('Forest Canopy', '#253E35', AppColors.forestCanopy),
                _ColorSwatchTile('Vineyard Ochre', '#D6A36A', AppColors.vineyardOchre),
                _ColorSwatchTile('Riverstone Cream', '#F5F3EC', AppColors.riverstoneCream),
                _ColorSwatchTile('Deccan Charcoal', '#26332F', AppColors.deccanCharcoal),
                _ColorSwatchTile('Success', '#287D52', AppColors.success),
                _ColorSwatchTile('Warning', '#D69B39', AppColors.warning),
                _ColorSwatchTile('Alert', '#BC4842', AppColors.alert),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 3. Typography & Devanagari
          const SectionHeader(title: 'Typography & Tabular Figures'),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Display Medium (Bold)', style: theme.textTheme.displayMedium),
                const SizedBox(height: AppSpacing.xs),
                Text('Headline Medium (Semibold)', style: theme.textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.xs),
                Text('Body Large (Regular) — Nashik Citylink', style: theme.textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.xs),
                Text('मराठी: नाशिक रोड ते सीबीएस • हिन्दी: नासिक रोड से सीबीएस', style: theme.textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      '08:45 AM',
                      style: AppTypography.tabularNumeric(theme.textTheme.titleMedium),
                    ),
                    Text(
                      'Route 204A',
                      style: AppTypography.tabularNumeric(theme.textTheme.titleMedium),
                    ),
                    Text(
                      '₹25.00',
                      style: AppTypography.tabularNumeric(theme.textTheme.titleMedium),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 4. Buttons
          const SectionHeader(title: 'Buttons (48px+ Touch Target)'),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PrimaryButton(
                  label: 'Primary Action',
                  icon: LucideIcons.navigation,
                  isLoading: _isLoading,
                  onPressed: () => setState(() => _isLoading = !_isLoading),
                ),
                const SizedBox(height: AppSpacing.sm),
                SecondaryButton(
                  label: 'Secondary Action',
                  icon: LucideIcons.mapPin,
                  isLoading: _isLoading,
                  onPressed: () => setState(() => _isLoading = !_isLoading),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    AppTextButton(
                      label: 'Text Action',
                      onPressed: () {},
                    ),
                    const PrimaryButton(
                      label: 'Disabled',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 5. Inputs
          const SectionHeader(title: 'Inputs'),
          const SizedBox(height: AppSpacing.sm),
          const AppCard(
            child: Column(
              children: <Widget>[
                AppTextField(
                  label: 'Origin Stop',
                  hintText: 'Search bus stop or landmark',
                  prefixIcon: Icon(LucideIcons.search, size: 18),
                ),
                SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Destination Stop',
                  hintText: 'Enter destination',
                  errorText: 'Please select a valid Citylink stop',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 6. Badges, Chips & ETA
          const SectionHeader(title: 'Badges, Status Chips & ETA'),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        RouteNumberBadge(routeNumber: '101'),
                        SizedBox(width: AppSpacing.sm),
                        RouteNumberBadge(routeNumber: '204A', compact: true),
                      ],
                    ),
                    ETAIndicator(minutes: 4),
                    ETAIndicator(minutes: 12, isLive: false),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    StatusChip(
                      label: l10n.statusOnTime,
                      status: TransitStatus.success,
                    ),
                    StatusChip(
                      label: l10n.statusDelayed,
                      status: TransitStatus.warning,
                    ),
                    StatusChip(
                      label: l10n.statusDisrupted,
                      status: TransitStatus.alert,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 7. InfoCard & States
          const SectionHeader(title: 'Cards & Feedback States'),
          const SizedBox(height: AppSpacing.sm),
          const InfoCard(
            icon: LucideIcons.info,
            title: 'Godavari Modern',
            message:
                'Warm Riverstone Cream surfaces in light mode; Forest Canopy surfaces in dark mode.',
          ),
          const SizedBox(height: AppSpacing.md),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SkeletonLoader(height: 18, width: 140),
                SizedBox(height: AppSpacing.sm),
                SkeletonLoader(height: 14),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: EmptyState(
              title: 'No Saved Stops',
              message: 'Pin your daily commute stops for instant departure times.',
              actionLabel: 'Browse Stops',
              onAction: () {},
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: ErrorState(
              title: 'Live Feed Unavailable',
              message: 'Showing scheduled timetable until GPS reconnects.',
              retryLabel: l10n.actionRetry,
              onRetry: () {},
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorSwatchTile extends StatelessWidget {
  const _ColorSwatchTile(this.name, this.hex, this.color);

  final String name;
  final String hex;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SizedBox(
      width: 102,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.6),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            name,
            style: theme.textTheme.labelMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            hex,
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
