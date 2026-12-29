import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/generated/app_localizations.dart';
import 'core/l10n/locale_provider.dart';
import 'core/providers/settings_providers.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'shared/widgets/offline_banner.dart';

class NashikTransitApp extends ConsumerWidget {
  const NashikTransitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final Locale locale = ref.watch(localeProvider);
    final AccessibilitySettings a11y = ref.watch(accessibilityProvider);
    final bool isOffline = ref.watch(offlineModeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(highContrast: a11y.highContrast),
      darkTheme: AppTheme.dark(highContrast: a11y.highContrast),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
      builder: (context, child) {
        final MediaQueryData mq = MediaQuery.of(context);
        final TextScaler effectiveTextScaler =
            a11y.largerText && mq.textScaler.scale(1.0) < 1.25
                ? const TextScaler.linear(1.25)
                : mq.textScaler;
        final MediaQueryData adjusted = mq.copyWith(
          disableAnimations: a11y.reducedMotion || mq.disableAnimations,
          textScaler: effectiveTextScaler,
        );

        return MediaQuery(
          data: adjusted,
          child: Column(
            children: <Widget>[
              if (isOffline) const OfflineBanner(),
              Expanded(child: child ?? const SizedBox.shrink()),
            ],
          ),
        );
      },
    );
  }
}
