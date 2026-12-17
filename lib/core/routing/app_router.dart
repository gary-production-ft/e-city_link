import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/alerts/presentation/notification_preferences_screen.dart';
import '../../features/alerts/presentation/service_alerts_screen.dart';
import '../../features/design_showcase/presentation/design_showcase_screen.dart';
import '../../features/favorites/presentation/saved_routes_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/live_map/presentation/live_map_screen.dart';
import '../../features/onboarding/presentation/language_selection_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/routes/presentation/route_details_screen.dart';
import '../../features/routes/presentation/route_discovery_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/stops/presentation/stop_details_screen.dart';
import '../../features/tickets/presentation/tickets_screen.dart';
import '../../features/trip_planner/presentation/trip_planner_screen.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import 'app_routes.dart';

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splashPath,
    routes: <RouteBase>[
      GoRoute(
        name: AppRoutes.splashName,
        path: AppRoutes.splashPath,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: AppRoutes.languageSelectionName,
        path: AppRoutes.languageSelectionPath,
        builder: (context, state) => const LanguageSelectionScreen(),
      ),
      GoRoute(
        name: AppRoutes.onboardingName,
        path: AppRoutes.onboardingPath,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShellScaffold(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                name: AppRoutes.homeName,
                path: AppRoutes.homePath,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                name: AppRoutes.planName,
                path: AppRoutes.planPath,
                builder: (context, state) => const TripPlannerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                name: AppRoutes.liveMapName,
                path: AppRoutes.liveMapPath,
                builder: (context, state) => const LiveMapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                name: AppRoutes.ticketsName,
                path: AppRoutes.ticketsPath,
                builder: (context, state) => const TicketsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                name: AppRoutes.settingsName,
                path: AppRoutes.settingsPath,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        name: AppRoutes.routesName,
        path: AppRoutes.routesPath,
        builder: (context, state) => const RouteDiscoveryScreen(),
      ),
      GoRoute(
        name: AppRoutes.routeDetailsName,
        path: AppRoutes.routeDetailsPath,
        builder: (context, state) {
          final String routeId = state.pathParameters['routeId'] ?? '';
          return RouteDetailsScreen(routeId: routeId);
        },
      ),
      GoRoute(
        name: AppRoutes.stopDetailsName,
        path: AppRoutes.stopDetailsPath,
        builder: (context, state) {
          final String stopId = state.pathParameters['stopId'] ?? '';
          return StopDetailsScreen(stopId: stopId);
        },
      ),
      GoRoute(
        name: AppRoutes.alertsName,
        path: AppRoutes.alertsPath,
        builder: (context, state) => const ServiceAlertsScreen(),
      ),
      GoRoute(
        name: AppRoutes.notificationPrefsName,
        path: AppRoutes.notificationPrefsPath,
        builder: (context, state) => const NotificationPreferencesScreen(),
      ),
      GoRoute(
        name: AppRoutes.savedRoutesName,
        path: AppRoutes.savedRoutesPath,
        builder: (context, state) => const SavedRoutesScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          name: AppRoutes.designShowcaseName,
          path: AppRoutes.designShowcasePath,
          builder: (context, state) => const DesignShowcaseScreen(),
        ),
    ],
  );
});

class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
