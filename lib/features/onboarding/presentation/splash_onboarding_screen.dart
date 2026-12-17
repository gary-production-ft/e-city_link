import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/app_spacing.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/brand_logo.dart';

class SplashOnboardingScreen extends StatelessWidget {
  const SplashOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const BrandLogo(size: 88),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.appName,
                style: theme.textTheme.displayMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.brandTagline,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: l10n.actionContinue,
                expand: true,
                onPressed: () => context.goNamed(AppRoutes.homeName),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
