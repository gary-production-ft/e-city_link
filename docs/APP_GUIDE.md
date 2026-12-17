# Nashik Transit App Guide

This guide explains the passenger journey, available screens, how data moves
through the app, where features are implemented, and which parts are prototypes.
It describes the current code, not a future production design.

## What the app does

Nashik Transit is a Flutter passenger app prototype for exploring Citylink bus
routes, stops, arrivals, journey options, live buses, service alerts, saved
items, and digital-ticket flows. The interface supports English, Marathi, and
Hindi, light and dark themes, and several accessibility preferences.

Most transit and payment data is currently supplied by local mock repositories.
The app has backend integration notes, but the live API, real payments, and
push-notification delivery are not connected.

## Passenger flow

```mermaid
flowchart TD
    A[Launch app] --> B[Splash screen]
    B --> C{Onboarding completed before?}
    C -->|Yes| H[Home]
    C -->|No| L[Choose language]
    L --> O[Three onboarding pages]
    O -->|Skip or finish| P[Save completion preference]
    P --> H
    H --> N[Five-tab navigation]
    N --> HM[Home dashboard]
    N --> JP[Journey planner]
    N --> LM[Live map]
    N --> TK[My tickets]
    N --> ST[Settings]
    HM --> RD[Route discovery]
    RD --> RT[Route details]
    RT --> SD[Stop details]
    HM --> SD
    HM --> SA[Service alerts]
    JP --> JR[Select an itinerary]
    LM --> SD
    TK --> PT[Choose route, passengers, and mock payment method]
    PT --> QR[Ticket and QR view]
    ST --> SV[Saved routes and stops]
    ST --> NP[Notification preferences]
```

### Text alternative to the diagram

1. On launch, the splash screen waits about 1.4 seconds. It checks the saved
   onboarding-completed preference.
2. Returning users go directly to Home. First-time users choose English,
   Marathi, or Hindi, then move through three onboarding pages. Skip and Get
   Started both save completion and open Home.
3. Home and the five persistent bottom tabs provide the main app sections:
   Home, Plan, Live Map, Tickets, and Settings.
4. From Home, a passenger can open route discovery, a journey plan, the live
   map, alerts, or a nearby stop. Route discovery opens route details; route
   details and the live map can open stop details.
5. In the planner, the passenger enters an origin and destination, chooses
   when to travel, and reviews itinerary options and a map preview.
6. In Tickets, the passenger chooses a route, one to four passengers, and a
   payment method. The prototype creates a mock ticket, then opens its QR
   view. No real payment is made.
7. Settings contains saved places, favourites, language and theme selection,
   accessibility options, notification preferences, and an offline-banner
   preview.

## Features and where they live

### Startup, language, and onboarding

- The app starts at `/splash`. After its short animation, `SplashScreen` reads
  the persisted onboarding flag and routes to Home or language selection.
- Language selection immediately changes the active locale. Continue opens
  three swipeable onboarding pages; Skip and Get Started complete onboarding.
- Locale and onboarding completion are stored with SharedPreferences.
- Implementation: [app entry point](../lib/main.dart),
  [app configuration](../lib/app.dart),
  [router](../lib/core/routing/app_router.dart),
  [splash screen](../lib/features/onboarding/presentation/splash_screen.dart),
  [language selection](../lib/features/onboarding/presentation/language_selection_screen.dart),
  [onboarding](../lib/features/onboarding/presentation/onboarding_screen.dart),
  [locale provider](../lib/core/l10n/locale_provider.dart).

### Home dashboard

- Shows a time-based greeting, route search shortcut, and quick links to the
  planner, routes, live map, and alerts.
- Shows nearby stops, a short list of upcoming buses, and the first service
  alert. Pull-to-refresh invalidates the nearby-stop and alert data.
- Loading, empty, and retryable error states use shared widgets.
- Implementation: [home screen](../lib/features/home/presentation/home_screen.dart).

### Journey planner

- Starts with CBS as origin and College Road as destination.
- Supports swapping the endpoints, leaving now or choosing a departure time,
  selecting an itinerary, and viewing segment instructions and a map preview.
- The mock planner resolves stop names, finds direct routes, and can provide a
  one-transfer option through CBS.
- Implementation: [planner screen](../lib/features/trip_planner/presentation/trip_planner_screen.dart),
  [journey repository contract](../lib/core/domain/repositories/journey_repository.dart),
  [mock journey repository](../lib/core/data/repositories/mock_journey_repository.dart).

### Routes and stops

- Route discovery searches route number, name, origin, or destination. Filters
  show all routes, electric routes, or favourites.
- Route details show route information, a map, route stops, a live-tracking
  shortcut, and a favourite control.
- Stop details show routes serving the stop, arrival estimates, and stop
  facilities such as wheelchair accessibility, shelter, and digital displays.
- Routes and stops can be favourited and opened from the Saved screen.
- Implementation: [route discovery](../lib/features/routes/presentation/route_discovery_screen.dart),
  [route details](../lib/features/routes/presentation/route_details_screen.dart),
  [stop details](../lib/features/stops/presentation/stop_details_screen.dart),
  [saved routes and stops](../lib/features/favorites/presentation/saved_routes_screen.dart).

### Live map

- Displays bus and stop markers, route lines, and a draggable vehicle-details
  panel. Selecting a bus changes the selected vehicle; selecting a stop opens
  its details.
- The map is behind the `TransitMapView` abstraction. Its current
  `FlutterMapTransitView` implementation uses OpenStreetMap tiles.
- The mock bus repository emits updated positions about every 2.5 seconds.
  These are simulated positions, not a vehicle-tracking feed.
- Map tiles require network access and follow the OpenStreetMap tile usage
  policy.
- Implementation: [live map screen](../lib/features/live_map/presentation/live_map_screen.dart),
  [map abstraction](../lib/shared/widgets/map/transit_map_view.dart),
  [Flutter Map adapter](../lib/shared/widgets/map/flutter_map_transit_view.dart),
  [simulated live buses](../lib/core/data/repositories/mock_live_bus_repository.dart).

### Tickets and QR display

- Tickets has Active and History views and starts with sample tickets.
- Purchase allows choosing from the first five routes, one to four passengers,
  and UPI, card, or wallet as a mock payment method.
- The mock payment repository creates a ticket valid for two hours and returns
  a receipt. The new ticket is added to in-memory state and its QR sheet opens.
- The QR sheet displays the ticket payload and countdown, temporarily raises
  app screen brightness, then restores brightness when closed.
- Tickets and purchases are not persisted across app restarts. The QR payload
  is sample data and is not a server-signed travel credential.
- Implementation: [ticket state and repository provider](../lib/core/providers/ticket_providers.dart),
  [tickets screen](../lib/features/tickets/presentation/tickets_screen.dart),
  [purchase screen](../lib/features/tickets/presentation/purchase_ticket_screen.dart),
  [QR sheet](../lib/features/tickets/presentation/ticket_qr_sheet.dart),
  [mock payment repository](../lib/core/data/repositories/mock_payment_repository.dart).

### Service alerts

- Home shows a preview of the first alert. The Alerts screen lists severity,
  update label, description, and affected route numbers.
- The screen can refresh its repository provider.
- Implementation: [service alerts screen](../lib/features/alerts/presentation/service_alerts_screen.dart),
  [alert repository contract](../lib/core/domain/repositories/alert_repository.dart).

### Favourites and saved places

- Route and stop favourite IDs are stored locally and shown together on the
  Saved screen.
- Home and Work place names can be edited in Settings and saved locally. They
  are not currently wired into the planner's initial values.
- Implementation: [preference providers](../lib/core/providers/preferences_providers.dart),
  [settings screen](../lib/features/settings/presentation/settings_screen.dart),
  [saved screen](../lib/features/favorites/presentation/saved_routes_screen.dart).

### Settings and accessibility

- Language: English, Marathi, or Hindi.
- Theme: system, light, or dark.
- Accessibility: larger text, reduced motion, and high contrast. These settings
  are applied by the app theme and root `MediaQuery`.
- Notifications: locally saved preferences for arrival reminders, service
  disruptions, and electric-fleet updates. They do not register or deliver
  notifications yet.
- Offline mode: toggles an offline banner preview; it does not provide offline
  data caching.
- Theme selection and the offline preview are in-memory settings. Language,
  accessibility options, notification options, saved places, favourites, and
  onboarding completion use SharedPreferences.
- Implementation: [settings providers](../lib/core/providers/settings_providers.dart),
  [locale provider](../lib/core/l10n/locale_provider.dart),
  [theme provider](../lib/core/theme/theme_provider.dart),
  [app root](../lib/app.dart),
  [settings screen](../lib/features/settings/presentation/settings_screen.dart),
  [notification preferences](../lib/features/alerts/presentation/notification_preferences_screen.dart).

### Design showcase

- A debug-only screen demonstrates brand colors, typography, buttons, inputs,
  route badges, status chips, cards, and feedback states.
- It is reachable from Home or Settings in debug builds and is not part of the
  normal production navigation.
- Implementation: [showcase screen](../lib/features/design_showcase/presentation/design_showcase_screen.dart),
  [design system](../lib/core/design_system/design_system.dart).

## How the implementation is structured

### Startup and navigation

1. `main()` initializes Flutter and wraps the app in Riverpod's `ProviderScope`.
2. `NashikTransitApp` reads theme, locale, accessibility, offline-banner, and
   router providers, then builds `MaterialApp.router`.
3. `GoRouter` starts at `/splash`. The five primary destinations are branches
   of a `StatefulShellRoute.indexedStack`, so each tab retains its navigation
   state while switching tabs.
4. Detail and utility destinations use named routes with IDs such as
   `/routes/:routeId` and `/stops/:stopId`.

Key files: [main.dart](../lib/main.dart), [app.dart](../lib/app.dart),
[route table](../lib/core/routing/app_router.dart), and
[route constants](../lib/core/routing/app_routes.dart).

### Data and state

The typical transit-data path is:

1. A screen watches a Riverpod provider.
2. The provider calls an abstract domain repository such as `RouteRepository`
   or `JourneyRepository`.
3. The provider currently supplies a `Mock*Repository` implementation.
4. The mock reads `NashikMockData`, or emits simulated bus updates.
5. The screen renders loading, success, empty, or retryable error UI.

`FutureProvider` is used for one-time route, stop, and alert reads.
`StreamProvider` is used for bus positions. Notifiers manage local preferences
and in-memory ticket state. Repository interfaces and their implementations
are in [domain repositories](../lib/core/domain/repositories/repositories.dart),
[transit providers](../lib/core/providers/transit_providers.dart),
[ticket providers](../lib/core/providers/ticket_providers.dart), and
[mock data](../lib/core/data/nashik_mock_data.dart).

### Presentation, theme, and localization

- Screens are grouped by feature under `lib/features/<feature>/presentation/`.
- Reusable buttons, cards, text fields, status chips, route badges, loading and
  error states, and navigation are under `lib/shared/widgets/`.
- Theme colors, spacing, radii, elevation, motion, and typography are
  centralized under `lib/core/design_system/` and `lib/core/theme/`.
- English, Marathi, and Hindi localizations are generated under
  `lib/core/l10n/generated/`. Edit the source localization files and regenerate
  rather than hand-editing generated Dart files.

### Mock data and backend boundary

`NashikMockData` contains 32 sample stops, 8 routes, simulated fleet data, and
service alerts. The repository interfaces are the intended replacement point
for API implementations. The current API URLs are selected by `AppEnv`, and
the expected API shapes are described in the
[backend contract](./BACKEND_CONTRACT.md), but the providers still instantiate
mock repositories.

## Feature-to-source index

| Area | Main implementation |
| --- | --- |
| App startup and root settings | `lib/main.dart`, `lib/app.dart` |
| Navigation and route paths | `lib/core/routing/` |
| Domain models and repository interfaces | `lib/core/domain/` |
| Mock data and repository implementations | `lib/core/data/` |
| Riverpod state and providers | `lib/core/providers/` |
| Localization | `lib/core/l10n/` |
| Theme and design tokens | `lib/core/theme/`, `lib/core/design_system/` |
| Passenger screens | `lib/features/` |
| Reusable UI and map abstraction | `lib/shared/widgets/` |
| Automated tests | `test/` |
| Android build flavors | `android/app/build.gradle.kts` |

## Tests and checks

- `integration_flow_test.dart` covers splash, language selection, onboarding,
  Home, Tickets, and opening a ticket QR.
- Repository and provider tests cover mock routes, stops, arrivals, live bus
  updates, journeys, ticket creation, themes, and accessibility settings.
- Widget tests cover Home, the live map, tickets, settings, and reusable
  components.
- Localization and theme contrast have dedicated tests. Golden tests cover
  selected design-system components in light and dark themes.

Run the checks from the project root:

```powershell
flutter analyze
flutter test
```

## Run the Android development build

List connected devices, then run the dev flavor on the chosen device:

```powershell
flutter devices
flutter run --no-pub --flavor dev --dart-define=FLAVOR=dev -d <device-id>
```

`--no-pub` skips dependency resolution when `pubspec.yaml` has not changed. If
dependencies changed, run `flutter pub get` first and omit `--no-pub`.

Android flavors are `dev`, `staging`, and `prod`. Use the same flavor in
`--flavor` and `--dart-define=FLAVOR=...`. `flutter run` supports hot reload
with `r`, hot restart with `R`, and quit with `q`.

## Important production gaps

- Replace all mock transit repositories with API-backed implementations.
- Integrate a real payment provider and server-verified, signed ticket QR
  payloads before accepting fares.
- Implement actual notification registration and delivery.
- Add real offline storage and connectivity handling if offline mode is needed.
- Review OpenStreetMap tile usage for the expected production traffic, or
  replace the provider behind `TransitMapView`.
