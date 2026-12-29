import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nashik_transit/core/l10n/generated/app_localizations.dart';
import 'package:nashik_transit/core/routing/app_routes.dart';
import 'package:nashik_transit/features/onboarding/presentation/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'SplashScreen navigates to home when onboarding_completed is true',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'onboarding_completed': true,
      });

      final GoRouter router = GoRouter(
        initialLocation: '/',
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            name: AppRoutes.splashName,
            builder: (_, __) => const SplashScreen(),
          ),
          GoRoute(
            path: '/home',
            name: AppRoutes.homeName,
            builder: (_, __) => const Scaffold(body: Text('HOME_SCREEN')),
          ),
          GoRoute(
            path: '/language-selection',
            name: AppRoutes.languageSelectionName,
            builder: (_, __) => const Scaffold(body: Text('LANG_SCREEN')),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();

      expect(find.text('HOME_SCREEN'), findsOneWidget);
      expect(find.text('LANG_SCREEN'), findsNothing);
    },
  );
}
