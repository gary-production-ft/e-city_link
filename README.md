# Nashik Transit

<p align="center">
  <img src="./assets/branding/brand_symbol.svg" alt="Nashik Transit brand symbol" width="180">
</p>

<p align="center">
  <strong>A prototype Flutter passenger app for exploring Nashik Citylink transit.</strong><br>
  Routes, stops, journey planning, simulated live buses, favourites, alerts, and digital tickets.
</p>

> [!IMPORTANT]
> **Prototype status:** transit, live-bus positions, notifications, and payment are mock or in-memory experiences. QR tickets are not server-signed travel credentials, and no real fare is collected. Android configuration and Android build artifacts are present; the iOS project is present but the iOS build is unverified.

## Contents

- [At a glance](#at-a-glance)
- [Feature overview](#feature-overview)
- [Passenger journey](#passenger-journey)
- [Architecture and data path](#architecture-and-data-path)
- [Project map](#project-map)
- [Platform status](#platform-status)
- [Get started](#get-started)
- [Run and build](#run-and-build)
- [Test](#test)
- [Prototype boundaries](#prototype-boundaries)
- [Documentation](#documentation)

## At a glance

| Area | Current experience |
| --- | --- |
| Languages | English, Marathi (`मराठी`), and Hindi (`हिन्दी`) |
| Appearance | Light, dark, system, and high-contrast themes |
| Accessibility | Larger text, reduced motion, and high contrast |
| Navigation | Splash, onboarding, five-tab shell, and detail routes |
| Transit data | 32 sample stops, 8 routes, simulated arrivals, buses, and alerts |
| Data state | Riverpod providers, SharedPreferences, and in-memory tickets |

## Feature overview

<details open>
<summary><strong>Plan a journey</strong></summary>

- Search and filter routes.
- Review direct and one-transfer itineraries.
- Swap origins and destinations.
- Choose leave-now or departure-time options.
- Preview route segments and a stop map.

</details>

<details>
<summary><strong>Explore routes, stops, and live positions</strong></summary>

- Search route numbers, names, origins, or destinations.
- Open route details, stop details, route stops, and arrival estimates.
- View bus and stop markers on OpenStreetMap-based Flutter Map tiles.
- Receive simulated bus-position updates approximately every 2.5 seconds.

Map tiles require network access. The live bus stream is mock data, not a production vehicle feed.

</details>

<details>
<summary><strong>Manage saved items and preferences</strong></summary>

- Save favourite routes and stops.
- Store Home and Work place names locally.
- Switch language and theme.
- Configure larger text, reduced motion, and high contrast.
- Preview the offline banner; this toggle does not cache data.
- Save notification preferences locally. Notification delivery is not registered.

</details>

<details>
<summary><strong>Use the ticket prototype</strong></summary>

- Start with sample active, used, and expired tickets.
- Purchase a ticket for one to four passengers.
- Choose UPI, card, or wallet in a mock payment flow.
- View a generated QR payload and countdown.
- No real payment or server-verifiable travel credential is produced.

</details>

## Passenger journey

GitHub renders Mermaid diagrams as static images. The diagrams below are visual summaries, not JavaScript widgets.

```mermaid
flowchart TD
    A[Launch app] --> B[Splash screen]
    B --> C{Onboarding complete?}
    C -->|Yes| H[Home dashboard]
    C -->|No| L[Choose language]
    L --> O[Three onboarding pages]
    O --> H
    H --> T{Choose a destination}
    T --> R[Routes and stops]
    T --> P[Journey planner]
    T --> M[Live map]
    T --> A[Service alerts]
    T --> K[Ticket prototype]
    R --> D[Route or stop details]
    P --> I[Choose itinerary]
    M --> D
    K --> Q[Mock payment]
    Q --> QR[Ticket QR view]
```

**Plain-text equivalent**

1. Launch the app and pass through the splash screen.
2. Returning users open Home. First-time users choose a language and complete or skip onboarding.
3. From Home, choose routes and stops, the journey planner, live map, service alerts, or tickets.
4. Route and stop selections open details; the planner compares itinerary choices.
5. Live-map selections open stop details.
6. The ticket flow creates a mock ticket and opens a QR view.

## Architecture and data path

The app uses feature-first clean architecture, Riverpod, GoRouter, and abstract repositories.

```mermaid
flowchart LR
    UI[Feature screens] --> RP[Riverpod providers]
    RP --> IR[Domain repository interfaces]
    IR --> MR[Mock repositories]
    MR --> MD[Nashik mock data]
    MR --> LS[SharedPreferences]
    MR --> MEM[In-memory ticket state]
    IR -. replace for production .-> API[Backend API]
    UI --> DS[Design system]
    UI --> L10N[English, Marathi, Hindi]
```

**Plain-text equivalent**

- Feature screens watch Riverpod providers.
- Providers call abstract domain repository interfaces.
- The current implementations are mock repositories backed by Nashik sample data.
- Preferences use SharedPreferences; tickets use in-memory state.
- Real API implementations could replace mock repositories without rewriting screens.
- Theme, design tokens, and localization are shared across features.

For the detailed passenger flow and implementation notes, read the [application guide](docs/APP_GUIDE.md).

## Project map

| Path | Purpose |
| --- | --- |
| [`lib/main.dart`](lib/main.dart) | App entry point and Riverpod scope |
| [`lib/app.dart`](lib/app.dart) | Root theme, locale, accessibility, offline banner, and router |
| [`lib/core/routing/`](lib/core/routing/) | GoRouter routes and tab navigation |
| [`lib/core/domain/`](lib/core/domain/) | Models and repository contracts |
| [`lib/core/data/`](lib/core/data/) | Mock data and repository implementations |
| [`lib/core/providers/`](lib/core/providers/) | Transit, ticket, preference, theme, and settings providers |
| [`lib/core/l10n/`](lib/core/l10n/) | English, Marathi, and Hindi resources |
| [`lib/core/theme/`](lib/core/theme/) | App themes and theme providers |
| [`lib/core/design_system/`](lib/core/design_system/) | Brand colors, spacing, radii, motion, and typography |
| [`lib/features/`](lib/features/) | Feature screens |
| [`lib/shared/widgets/`](lib/shared/widgets/) | Reusable widgets and map abstraction |
| [`test/`](test/) | Widget, provider, repository, integration, locale, and golden tests |
| [`docs/`](docs/) | Application guide and backend integration contract |

## Platform status

| Platform | Status |
| --- | --- |
| Android | Configured for `dev`, `staging`, and `prod` flavors; debug APK artifacts have been produced in the workspace. |
| iOS | Runner project and schemes are present. A complete build and device verification have not been confirmed. |
| Web / desktop | No dedicated runner status is claimed. |

Android release signing reads `android/key.properties` when present. If it is absent, the Gradle release build falls back to debug signing for local testing.

## Get started

### Prerequisites

- Flutter SDK compatible with Dart `^3.9.2`
- Android SDK and an emulator or device for Android development
- Xcode and CocoaPods only for iOS development

### Setup

```powershell
flutter pub get
flutter gen-l10n
```

The app uses generated localization files under `lib/core/l10n/generated/`.
Edit the ARB source files in `lib/core/l10n/arb/`, then regenerate localization output.

## Run and build

```powershell
# Android development flavor
flutter run --flavor dev --dart-define=FLAVOR=dev

# List and target a connected Android/iOS device
flutter devices
flutter run --no-pub --flavor dev --dart-define=FLAVOR=dev -d <device-id>

# Android release APK
flutter build apk --release --flavor prod --dart-define=FLAVOR=prod

# iOS runner (build verification is not claimed)
flutter run -d <ios-device-id>
```

Android flavor names and Dart `FLAVOR` values should match: `dev`, `staging`, or `prod`.

## Test

```powershell
flutter analyze
flutter test
```

Existing tests cover repositories, providers, widgets, themes, contrast, localization, selected golden components, and the integration flow.

## Prototype boundaries

- Transit routes, stops, arrivals, alerts, and buses come from mock repositories.
- Payments create mock receipts and in-memory tickets; they do not charge a fare.
- QR payloads are sample strings, not signed or validated travel credentials.
- Notification preferences persist locally but do not register or deliver notifications.
- Offline mode only previews a banner; it does not cache transit data.
- Tickets and mock purchase state reset when the app restarts.
- Favourites, language, accessibility settings, saved places, onboarding state, and notification preferences use local storage where noted.
- Backend environment URLs exist in configuration and a backend contract document exists, but API and WebSocket implementations are not connected.

## Documentation

- [Application guide](docs/APP_GUIDE.md) - passenger flow, feature locations, data path, tests, and gaps
- [Backend integration contract](docs/BACKEND_CONTRACT.md) - proposed route, stop, live-bus, journey, alert, and payment shapes
- [Pub dependencies](pubspec.yaml) - Flutter and package requirements
- [Android flavor and signing configuration](android/app/build.gradle.kts)
- [Brand symbol](assets/branding/brand_symbol.svg)
- [App icon](assets/branding/app_icon.png)
