/// Named route constants and paths for Nashik Transit.
abstract final class AppRoutes {
  // 1-3. Splash, Language Selection, Onboarding
  static const String splashName = 'splash';
  static const String splashPath = '/splash';

  static const String languageSelectionName = 'language_selection';
  static const String languageSelectionPath = '/language';

  static const String onboardingName = 'onboarding';
  static const String onboardingPath = '/onboarding';

  // 4. Primary Bottom-Nav Shell Tabs
  static const String homeName = 'home';
  static const String homePath = '/home';

  static const String planName = 'plan';
  static const String planPath = '/plan';

  static const String liveMapName = 'live_map';
  static const String liveMapPath = '/live-map';

  static const String ticketsName = 'tickets';
  static const String ticketsPath = '/tickets';

  static const String settingsName = 'settings';
  static const String settingsPath = '/settings';

  // 5-10. Secondary Detail & Utility Screens
  static const String routesName = 'routes';
  static const String routesPath = '/routes';

  static const String routeDetailsName = 'route_details';
  static const String routeDetailsPath = '/routes/:routeId';

  static const String stopDetailsName = 'stop_details';
  static const String stopDetailsPath = '/stops/:stopId';

  static const String alertsName = 'alerts';
  static const String alertsPath = '/alerts';

  static const String notificationPrefsName = 'notification_prefs';
  static const String notificationPrefsPath = '/settings/notifications';

  static const String savedRoutesName = 'saved_routes';
  static const String savedRoutesPath = '/saved';

  // Dev-only Design System Showcase
  static const String designShowcaseName = 'design_showcase';
  static const String designShowcasePath = '/dev/design-system';
}
