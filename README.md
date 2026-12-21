<p align="center">
  <img src="./assets/branding/readme_hero.svg" alt="Nashik Transit — Godavari Modern & City Link AI" width="100%">
</p>

<p align="center">
  <a href="https://github.com/gary-production-ft/e-city_link/releases/latest">
    <img src="https://img.shields.io/badge/DOWNLOAD_APK-Android_Dev_Build-126B68?style=for-the-badge&logo=android&logoColor=white" alt="Download Android APK">
  </a>
  <img src="https://img.shields.io/badge/Flutter-Dart_%5E3.9.2-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/City_Link_AI-Gemini_3.5_%2F_3.8-4BB5AE?style=for-the-badge&logo=googlegemini&logoColor=white" alt="City Link AI">
  <img src="https://img.shields.io/badge/Languages-EN_%7C_%E0%A4%AE%E0%A4%B0%E0%A4%BE%E0%A4%A0%E0%A5%80_%7C_%E0%A4%B9%E0%A4%BF%E0%A4%A8%E0%A5%8D%E0%A4%A6%E0%A5%80-253E35?style=for-the-badge" alt="Languages">
  <img src="https://img.shields.io/badge/Evals-330%2F330_Passed-287D52?style=for-the-badge" alt="Evals Passed">
</p>

<p align="center">
  <strong>A modern Flutter passenger app prototype for Nashik Citylink — routes, stops, journey planning, simulated live buses, digital QR tickets, and City Link AI voice/chat assistance.</strong>
</p>

<p align="center">
  <a href="#-direct-download">Download APK</a> •
  <a href="#-interactive-architecture">Architecture</a> •
  <a href="#-city-link-ai-p0">City Link AI</a> •
  <a href="#-core-features">Features</a> •
  <a href="#-verification--tests">Test Results</a> •
  <a href="#-quickstart">Quickstart</a>
</p>

---

> [!IMPORTANT]
> **Honest Prototype Status:** Transit routes, live-bus positions, notifications, and payments use **mock / in-memory** implementations. QR tickets are not server-signed travel credentials, and no real fare is charged. **City Link AI** runs in `MOCK_MODE=true` until `GEMINI_API_KEY` is supplied server-side in `assistant_gateway/.env`. Security is aligned with recognised standards (OWASP MASVS/ASVS, OWASP LLM Top 10, DPDP Act) — **alignment, not certification**. Independent penetration testing is **PLANNED**.

---

## 📥 Direct Download

| Platform | Artifact | How to Get It |
| --- | --- | --- |
| **Android (APK)** | `app-dev-debug.apk` (`in.nashiktransit.app.dev`) | [**Latest GitHub Release →**](https://github.com/gary-production-ft/e-city_link/releases/latest) *(upload local APK from `build/app/outputs/flutter-apk/app-dev-debug.apk` to Releases for one-click sharing — binaries are not committed to Git)* |
| **Build Locally** | Debug / Release APK | `flutter build apk --release --flavor prod --dart-define=FLAVOR=prod` |
| **iOS** | Runner project included | Build & device verification **unverified** |

<details>
<summary><strong>📲 First-time Android install tip</strong></summary>

1. Download `app-dev-debug.apk` from the latest Release (or build locally).
2. Allow **Install unknown apps** for your browser/file manager if prompted.
3. Open **Nashik Transit Dev** → pick English, मराठी, or हिन्दी → tap the floating **liquid-glass mic orb** on Home to try **City Link AI**.

</details>

---

## 🧭 Interactive Architecture

<p align="center">
  <img src="./assets/branding/readme_architecture.svg" alt="Animated Nashik Transit and City Link AI Architecture" width="100%">
</p>

<details>
<summary><strong>🔄 Expand Mermaid Passenger Journey Diagram</strong></summary>

```mermaid
flowchart TD
    A[Launch App] --> B[Splash Screen]
    B --> C{Onboarding Complete?}
    C -->|Yes| H[Home Dashboard + Mic Orb]
    C -->|No| L[Language Selection: EN / MR / HI]
    L --> O[3-Page Onboarding]
    O --> H
    H --> AI[City Link AI Sheet]
    H --> P[Journey Planner]
    H --> M[Live Map • 2.5s Updates]
    H --> T[Digital QR Tickets]
    H --> R[Routes & Stops]
    H --> AL[Service Alerts]
    AI --> CONF{State-changing action?}
    CONF -->|Yes| YN[Big Yes / No Card]
    CONF -->|Emergency| EM[112 + Helpline Bypass]
```

</details>

---

## ✨ Core Features

| Area | What Works Today |
| --- | --- |
| **Languages** | Instant switching: **English**, **Marathi (`मराठी`)**, **Hindi (`हिन्दी`)** with Devanagari-safe `Noto Sans Devanagari` line heights |
| **Design System** | **Godavari Modern** palette + liquid-glass surfaces, solid high-contrast text areas, light / dark / system / high-contrast themes |
| **Accessibility** | Larger text scaling (up to 200%), reduced-motion toggle, WCAG AA contrast tests, explicit loading/empty/error states |
| **Live Map & Routes** | **8 Nashik routes** (incl. Green Line electric `401E` / `501E`), **32 stops**, OpenStreetMap via `flutter_map`, simulated `~2.5s` bus updates |
| **Journey Planner** | Direct & one-transfer itineraries (e.g., via CBS), origin/destination swap, leave-now / departure-time picker |
| **Digital Tickets** | 1–4 passengers, mock UPI/card/wallet flow, generated QR payload with auto screen-brightness boost for outdoor scanning |
| **City Link AI (P0)** | Floating liquid-glass mic orb on Home, push-to-talk interface, streaming chat, replay/speed/stop, Yes/No confirmation, `112` emergency bypass |

<details>
<summary><strong>🗂 Explore Project Structure</strong></summary>

| Path | Responsibility |
| --- | --- |
| [`lib/main.dart`](lib/main.dart) / [`lib/app.dart`](lib/app.dart) | Entry point, Riverpod scope, theme, locale, accessibility & router |
| [`lib/core/design_system/`](lib/core/design_system/) | Godavari Modern colors, spacing, radii, elevation, and motion tokens |
| [`lib/core/domain/`](lib/core/domain/) | Models and swappable repository interfaces |
| [`lib/core/data/`](lib/core/data/) | `// MOCK` Nashik dataset and repository implementations |
| [`lib/features/assistant/`](lib/features/assistant/) | **City Link AI** domain, fakes/mocks, Riverpod state, mic orb, sheet & Privacy screen |
| [`lib/features/`](lib/features/) | Home, Trip Planner, Live Map, Routes, Stops, Tickets, Alerts, Favourites, Settings |
| [`../assistant_gateway/`](../assistant_gateway/) | Zero-dependency **Node.js 24** gateway (`POST /assistant/chat` SSE, `GET /health`, 16 tools) |
| [`../docs/city_link_ai/README.md`](../docs/city_link_ai/README.md) | ADRs, threat model, runbooks, `en`/`mr`/`hi` privacy notices & 3-min demo script |

</details>

---

## 🤖 City Link AI (P0)

Built so first-time smartphone users and Marathi, Hindi, or English riders get fast, safe answers without hunting through menus.

- **Server-side Gemini models** (`assistant_gateway/config/models.json`, **no key in Flutter/APK**):
  - Primary: `gemini-3.5-flash-lite`
  - Fallback: `gemini-3.8-flash`
  - Live Voice (P1): `gemini-3.8-live` (`POST /assistant/voice-token` stubbed at HTTP `501`)
- **Safety by design**:
  - **Emergency bypass**: Mentions of accident, fire, harassment, or medical emergency skip the LLM and return **112** + helpline `[FILL IN]` immediately.
  - **Confirm before acting**: Ticket purchases, language changes, reminders, and saved places always return a big **Yes / No** confirmation card.
  - **Fallback chain**: `primary → secondary → rule-based FAQ → helpline` with timeouts, retry/backoff + jitter, and circuit breaker.
  - **Privacy first**: No raw audio stored by default, PII-masked structured logs, opt-in transcripts, and a one-tap **Delete conversation history** screen.

---

## ✅ Verification & Tests

| Suite | Status | Real Result |
| --- | --- | --- |
| Gateway unit & HTTP SSE (`npm test`) | Executed | **10 / 10 passed** |
| Gateway evals (`npm run eval`, 330 labelled Qs) | Executed | **330 / 330 passed** (`100%` read-only, confirmation, emergency & red-team) |
| Flutter static analysis (`flutter analyze`) | Executed | **No issues found** |
| City Link AI Flutter tests (`test/assistant_test.dart`) | Executed | **8 / 8 passed** |
| `k6` load test (`assistant_gateway/test/load_k6.js`) | Written, not run | Designed for staging infrastructure |
| Independent pen-test & Marathi field voice study | Pending | **PLANNED / P1** |

---

## 🚀 Quickstart

<details open>
<summary><strong>1. Run the Flutter App</strong></summary>

```powershell
flutter pub get
flutter gen-l10n
flutter run --no-enable-impeller --flavor dev --dart-define=FLAVOR=dev
```

</details>

<details>
<summary><strong>2. Run the Assistant Gateway (Local MOCK or Live Gemini)</strong></summary>

```powershell
cd ..\assistant_gateway
Copy-Item .env.example .env
# Optional: add GEMINI_API_KEY=... in .env (gitignored).
# Leave empty or keep MOCK_MODE=true for scripted demo mode.
npm start
# Health check: GET http://127.0.0.1:8787/health
```

</details>

<details>
<summary><strong>3. Run All Checks</strong></summary>

```powershell
# Flutter
flutter analyze
flutter test

# Gateway
cd ..\assistant_gateway
npm test
npm run eval
```

</details>

---

## 📚 Documentation

- [Application Guide](docs/APP_GUIDE.md) — full passenger flow, screen map, and prototype boundaries
- [Backend Integration Contract](docs/BACKEND_CONTRACT.md) — REST/WebSocket payload shapes
- [City Link AI ADRs, Threat Model & Runbooks](../docs/city_link_ai/README.md)
- [Presentation Deck (HTML)](../nashik-transit-deck.html) • [Presentation Deck (12-page PDF)](../nashik-transit-deck.pdf)
- [Brand Symbol](assets/branding/brand_symbol.svg) • [App Icon](assets/branding/app_icon.png)
