# Nashik Transit — Public Pilot Launch Checklist

| Area | Check | Status | Evidence |
|---|---|---|---|
| **Flutter Static Analysis** | `flutter analyze` | PASS | 0 errors, 0 warnings (4 info lints) |
| **Flutter Unit & Widget Tests** | `flutter test` | PASS | 38/38 tests passed |
| **Backend Build & Tests** | `npm run build && npm test` | PASS | `tsc` clean; 8/8 tests passed (`health`, `workflows`, `assistant_security`) |
| **Android `INTERNET` Permission** | `AndroidManifest.xml` | PASS | `<uses-permission android:name="android.permission.INTERNET" />` present |
| **Release Signing Guard** | `build.gradle.kts` | PASS | No debug key fallback on release |
| **Release APK Build** | `flutter build apk --release --flavor prod` | UNVERIFIED | R8 `play.core` rule added to `proguard-rules.pro`; re-build required |
| **Live Authority Feeds** | GTFS / GTFS-RT URLs | UNVERIFIED | Waiting for authority URLs (`TRANSIT_ADAPTER=simulator`, labelled `Demo`) |
| **Live Payments** | Razorpay Live Keys + Webhook | UNVERIFIED | Waiting for authority merchant account (`PAYMENT_ADAPTER=simulator`) |
| **Helpline Number** | `HELPLINE_NUMBER` config | UNVERIFIED | Hidden in UI until authority provides verified number |
| **Accessibility** | TalkBack / VoiceOver / 200% text | PARTIAL | 200% text & contrast tested in widget tests; physical TalkBack/VoiceOver UNVERIFIED |
| **Load & Backup Restore** | k6 load test + `pg_restore` drill | UNVERIFIED | Runbook documented; requires staging environment |
