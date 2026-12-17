import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/design_system/app_spacing.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/routing/app_routes.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/brand_logo.dart';
import '../../../shared/widgets/eta_indicator.dart';
import '../../../shared/widgets/route_number_badge.dart';

class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final Locale currentLocale = ref.watch(localeProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: ListView(
                  children: <Widget>[
                    const SizedBox(height: AppSpacing.md),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: BrandLogo(showWordmark: true),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.languageTitle,
                      style: theme.textTheme.headlineLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.languageChooseSubtitle,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _LanguageOptionCard(
                      label: l10n.languageEnglish,
                      subtitle: 'English (India)',
                      selected: currentLocale == AppLocales.en,
                      onTap: () => ref
                          .read(localeProvider.notifier)
                          .setLocale(AppLocales.en),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _LanguageOptionCard(
                      label: l10n.languageMarathi,
                      subtitle: 'Marathi • मराठी',
                      selected: currentLocale == AppLocales.mr,
                      onTap: () => ref
                          .read(localeProvider.notifier)
                          .setLocale(AppLocales.mr),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _LanguageOptionCard(
                      label: l10n.languageHindi,
                      subtitle: 'Hindi • हिन्दी',
                      selected: currentLocale == AppLocales.hi,
                      onTap: () => ref
                          .read(localeProvider.notifier)
                          .setLocale(AppLocales.hi),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.languagePreviewLabel,
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      child: Row(
                        children: <Widget>[
                          const RouteNumberBadge(routeNumber: '101'),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  l10n.appName,
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  l10n.brandTagline,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const ETAIndicator(minutes: 4),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: l10n.actionContinue,
                expand: true,
                onPressed: () => context.goNamed(AppRoutes.onboardingName),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: theme.textTheme.titleMedium),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Icon(
            selected ? LucideIcons.checkCircle2 : LucideIcons.circle,
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
