import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/config/app_env.dart';
import '../../../core/design_system/app_spacing.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/providers/settings_providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../shared/widgets/widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _editPlace(
    BuildContext context, {
    required String title,
    required String initialValue,
    required ValueChanged<String> onSave,
  }) async {
    final TextEditingController controller =
        TextEditingController(text: initialValue);
    final AppLocalizations l10n = context.l10n;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: AppTextField(
          label: title,
          controller: controller,
        ),
        actions: <Widget>[
          AppTextButton(
            label: l10n.actionCancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
          PrimaryButton(
            label: l10n.actionSave,
            onPressed: () {
              final String trimmed = controller.text.trim();
              if (trimmed.isNotEmpty) onSave(trimmed);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final ThemeMode currentTheme = ref.watch(themeModeProvider);
    final Locale currentLocale = ref.watch(localeProvider);
    final AccessibilitySettings a11y = ref.watch(accessibilityProvider);
    final SavedPlaces places = ref.watch(savedPlacesProvider);
    final bool isOffline = ref.watch(offlineModeProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: <Widget>[
          // Profile Header
          AppCard(
            child: Row(
              children: <Widget>[
                const BrandLogo(),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(l10n.profileTitle, style: theme.textTheme.titleLarge),
                      Text(
                        '${l10n.profileSubtitle} • ${AppEnv.activeCity.cityName}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Saved Places & Favourites
          SectionHeader(title: l10n.savedPlacesTitle),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(LucideIcons.home),
                  title: Text(l10n.savedHome),
                  subtitle: Text(places.homeStopName),
                  trailing: const Icon(LucideIcons.pencil, size: 18),
                  onTap: () => _editPlace(
                    context,
                    title: l10n.savedHome,
                    initialValue: places.homeStopName,
                    onSave: ref.read(savedPlacesProvider.notifier).setHome,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(LucideIcons.briefcase),
                  title: Text(l10n.savedWork),
                  subtitle: Text(places.workStopName),
                  trailing: const Icon(LucideIcons.pencil, size: 18),
                  onTap: () => _editPlace(
                    context,
                    title: l10n.savedWork,
                    initialValue: places.workStopName,
                    onSave: ref.read(savedPlacesProvider.notifier).setWork,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(LucideIcons.bookmark),
                  title: Text(l10n.savedFavouritesTitle),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: () => context.pushNamed(AppRoutes.savedRoutesName),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Language
          SectionHeader(title: l10n.languageTitle),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                _ChoiceChipButton(
                  label: l10n.languageEnglish,
                  selected: currentLocale == AppLocales.en,
                  onTap: () => ref
                      .read(localeProvider.notifier)
                      .setLocale(AppLocales.en),
                ),
                _ChoiceChipButton(
                  label: l10n.languageMarathi,
                  selected: currentLocale == AppLocales.mr,
                  onTap: () => ref
                      .read(localeProvider.notifier)
                      .setLocale(AppLocales.mr),
                ),
                _ChoiceChipButton(
                  label: l10n.languageHindi,
                  selected: currentLocale == AppLocales.hi,
                  onTap: () => ref
                      .read(localeProvider.notifier)
                      .setLocale(AppLocales.hi),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Theme
          SectionHeader(title: l10n.themeTitle),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                _ChoiceChipButton(
                  label: l10n.themeSystem,
                  selected: currentTheme == ThemeMode.system,
                  onTap: () => ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(ThemeMode.system),
                ),
                _ChoiceChipButton(
                  label: l10n.themeLight,
                  selected: currentTheme == ThemeMode.light,
                  onTap: () => ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(ThemeMode.light),
                ),
                _ChoiceChipButton(
                  label: l10n.themeDark,
                  selected: currentTheme == ThemeMode.dark,
                  onTap: () => ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(ThemeMode.dark),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Accessibility
          SectionHeader(title: l10n.a11yTitle),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  title: Text(l10n.a11yLargerText),
                  value: a11y.largerText,
                  onChanged:
                      ref.read(accessibilityProvider.notifier).setLargerText,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(l10n.a11yReducedMotion),
                  value: a11y.reducedMotion,
                  onChanged:
                      ref.read(accessibilityProvider.notifier).setReducedMotion,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(l10n.a11yHighContrast),
                  value: a11y.highContrast,
                  onChanged:
                      ref.read(accessibilityProvider.notifier).setHighContrast,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Notifications & Offline Preview
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(LucideIcons.bell),
                  title: Text(l10n.notifTitle),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: () =>
                      context.pushNamed(AppRoutes.notificationPrefsName),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(LucideIcons.wifiOff),
                  title: Text(l10n.offlineBannerText),
                  value: isOffline,
                  onChanged:
                      ref.read(offlineModeProvider.notifier).setOffline,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // About & Privacy
          SectionHeader(title: l10n.aboutTitle),
          const SizedBox(height: AppSpacing.sm),
          InfoCard(
            icon: LucideIcons.shieldCheck,
            title: l10n.aboutVersion(AppEnv.appVersion, AppEnv.flavorLabel),
            message: l10n.privacyPlaceholder,
          ),

          if (kDebugMode) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: l10n.actionOpenShowcase,
              icon: LucideIcons.palette,
              expand: true,
              onPressed: () => context.pushNamed(AppRoutes.designShowcaseName),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChoiceChipButton extends StatelessWidget {
  const _ChoiceChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.touchTargetMin),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
