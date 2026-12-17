# Nashik Transit ("Godavari Modern")

A clean-architecture Flutter passenger app prototype for Nashik Citylink public transit, supporting **English**, **मराठी (Marathi)**, and **हिन्दी (Hindi)** in Light, Dark, and High-Contrast modes.

## Quick Start

```powershell
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run --dart-define=FLAVOR=dev
```

### Build Flavors (`dev` / `staging` / `prod`)
- Android `productFlavors` are configured in `android/app/build.gradle.kts` under `flavorDimensions += "env"`.
- Run with flavor + Dart define:
  ```powershell
  flutter run --flavor dev --dart-define=FLAVOR=dev
  flutter build apk --release --flavor prod --dart-define=FLAVOR=prod
  ```
- Release signing reads `android/key.properties` when present (falls back to debug signing for local testing).

## Architecture & Folder Structure

Feature-first clean architecture with Riverpod state management and GoRouter navigation:

```text
lib/
├── main.dart, app.dart
├── core/
│   ├── config/          # AppEnv (dev/staging/prod), CityConfig (multi-city hook)
│   ├── constants/       # AppConstants
│   ├── data/            # Mock data & Mock*Repository implementations
│   ├── design_system/   # AppColors, AppSpacing, AppRadius, AppElevation, AppMotion
│   ├── domain/          # Pure Dart models & abstract *Repository interfaces
│   ├── l10n/            # ARB files (en, mr, hi), generated localizations, LocaleNotifier
│   ├── providers/       # Riverpod providers (transit, tickets, preferences, settings)
│   ├── routing/         # AppRoutes & GoRouter StatefulShellRoute
│   ├── theme/           # AppTypography (Inter + Noto Sans Devanagari), AppTheme
│   └── utils/           # WCAG AA ContrastUtils
├── features/            # splash, language, onboarding, home, routes, live_map,
│                        # stops, trip_planner, tickets, alerts, favorites, settings,
│                        # design_showcase (debug-only)
└── shared/widgets/      # Reusable UI components, BrandLogo, TransitMapView
```

## Swapping Mock Repositories for a Real API

All UI screens depend exclusively on abstract repository interfaces via Riverpod providers in `lib/core/providers/transit_providers.dart` and `lib/core/providers/ticket_providers.dart`.

To plug in a real backend:
1. Implement `RouteRepository`, `StopRepository`, `LiveBusRepository`, `JourneyRepository`, `AlertRepository`, and `PaymentRepository` using your HTTP/WebSocket client targeting `AppEnv.apiBaseUrl`.
2. Replace the return value in each `Provider<*Repository>` (e.g. `routeRepositoryProvider`) without touching any UI widget.

## Swapping the Map Provider

Maps are decoupled behind `TransitMapView` (`lib/shared/widgets/map/transit_map_view.dart`).
- Current implementation: `FlutterMapTransitView` (OpenStreetMap tiles, zero API keys).
- To swap to Google Maps or Mapbox: create `GoogleMapTransitView extends TransitMapView` and point `TransitMapView.standard` to the new class.

## Design System Usage Guide ("Godavari Modern")

- **Never hardcode colors, spacing, or text styles.** Always use `AppColors`, `AppSpacing` (8pt scale: 4/8/16/24/32), `AppRadius` (cards 16–20, buttons 12–14), `Theme.of(context).textTheme`, and `AppTypography.tabularNumeric(...)` for timings, route numbers, and fares.
- **Contrast rules**: `AppColors.vineyardOchre` and `AppColors.sahyadriMist` must not be used as text on light `Riverstone Cream` backgrounds. Use `AppColors.warningTextLight` / `AppColors.alertTextLight` / `AppColors.successTextLight` for light-mode status text.
- **Reusable components**: `PrimaryButton`, `SecondaryButton`, `AppTextButton`, `AppTextField`, `AppCard`, `InfoCard`, `RouteNumberBadge`, `StatusChip`, `ETAIndicator`, `EmptyState`, `ErrorState`, `SkeletonLoader`, `OfflineBanner`, and `BrandLogo`.
