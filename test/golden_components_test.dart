import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/core/design_system/app_spacing.dart';
import 'package:nashik_transit/core/l10n/generated/app_localizations.dart';
import 'package:nashik_transit/core/theme/app_theme.dart';
import 'package:nashik_transit/shared/widgets/widgets.dart';

Widget _goldenSurface({
  required ThemeData theme,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const BrandLogo(showWordmark: true),
            const SizedBox(height: AppSpacing.md),
            const Row(
              children: <Widget>[
                RouteNumberBadge(routeNumber: '101'),
                SizedBox(width: AppSpacing.sm),
                StatusChip(
                  label: 'On time',
                  status: TransitStatus.success,
                ),
                SizedBox(width: AppSpacing.sm),
                ETAIndicator(minutes: 4, routeNumber: '101'),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Continue',
              onPressed: () {},
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('Golden: key design system components in light mode',
      (tester) async {
    await tester.pumpWidget(
      _goldenSurface(theme: AppTheme.light(useGoogleFonts: false)),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/components_light.png'),
    );
  });

  testWidgets('Golden: key design system components in dark mode',
      (tester) async {
    await tester.pumpWidget(
      _goldenSurface(theme: AppTheme.dark(useGoogleFonts: false)),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/components_dark.png'),
    );
  });
}
