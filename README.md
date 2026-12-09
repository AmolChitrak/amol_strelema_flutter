# CivicPulse — Constituency Analytics & Field Grievance Tracker

A Flutter mobile application built for political leadership and field workers to monitor constituency performance across **7 active political clients** and capture citizen grievances offline with reliable, duplicate-free synchronization.

---

## Active Political Clients

1. **Siddharth Shirole** — Shivajinagar (Pune)
2. **Rahul Kalate** — Chinchwad (PCMC, Pune)
3. **Atul Bhosale** — Karad South (Satara)
4. **Pankaj Bhoyar** — Wardha (Vidarbha)
5. **Pratap Adsul** — Daryapur / Amravati
6. **Shambhuraj Desai** — Patan (Satara)
7. **Ravindra Chavan** — Dombivli (Thane / MMR)

Constituency and ward analytics are loaded from local mock JSON (`assets/data/political_clients.json`), and grievance synchronization runs through `Dio` with an idempotent mock REST interceptor.

---

## Core Features & Screens

### Launch — Splash Screen
- 4-second animated launch screen (`FadeTransition` + `ScaleTransition`) that navigates cleanly to `MainShell` with proper `Timer` and `AnimationController` disposal.

### Screen 1 — Multi-Client Switcher & Statistics Dashboard
- Horizontal `ListView.builder` selector to switch across all 7 political clients.
- Selecting a client updates:
  - **Client Profile Card:** Name, constituency/region, total voters, polling booths, and active wards.
  - **KPI Summary Cards:** Voter outreach % and Resolved vs. Pending grievances.
  - **Sentiment Breakdown:** Visual positive / neutral / negative distribution bar.
  - **Live Synced Field Reports:** Synced grievances automatically update the matching client's pending count, sentiment breakdown, ward pending count, and ward top issue.
  - **Filterable Ward Summary:** Search by ward name or issue category, plus sentiment and high-pending filter chips.

### Screen 2 — Offline-First Field Grievance Form
- Validated input form with inline error messages on submit:
  - Citizen Name (letters only, minimum 2 characters)
  - 10-Digit Indian Mobile Number (digits only, starts with 6–9)
  - Cascading **Political Client → Ward** dropdowns
  - Issue Category dropdown
  - Citizen Sentiment chips (Positive / Neutral / Negative)
  - Optional Camera / Gallery photo attachment copied to persistent app storage
  - Grievance Notes (minimum 10 characters)
- Live active/inactive styling on **Save Offline** button, while remaining tappable to surface validation errors.
- Saves immediately to local **SQLite (`sqflite`)** with a unique UUID v4 `client_local_id` so zero data is lost offline.

### Screen 3 — Sync Queue & Connectivity Handling
- Displays all locally saved grievances with clear **`Pending Sync`** and **`Synced`** status badges.
- Real-time online/offline detection using `connectivity_plus`.
- **`Sync Now`** and per-item **`Sync / Retry`** triggers using `Dio` with loading indicators and error tracking (`sync_attempts`, `last_error`).
- **Duplicate Prevention (3 Layers):**
  1. SQLite `PRIMARY KEY` on `client_local_id` with `ConflictAlgorithm.ignore`.
  2. Client-side sync lock (`isSyncing` + in-flight `activeIds`) skipping already-synced rows.
  3. Server-side idempotency check via `X-Idempotency-Key` header in `DioClient`.

---

## Architecture & Project Structure

Structured using a feature-first modular Clean Architecture with **Riverpod** for state management:

```text
assets/data/
└── political_clients.json

lib/
├── main.dart
├── shell/
│   └── main_shell.dart
├── core/
│   ├── constants.dart
│   ├── theme.dart
│   ├── validators.dart
│   ├── database/app_database.dart
│   ├── network/
│   │   ├── connectivity_service.dart
│   │   └── dio_client.dart
│   ├── providers/core_providers.dart
│   └── widgets/common_widgets.dart
└── features/
    ├── splash/splash_screen.dart
    ├── dashboard/
    │   ├── models/client_models.dart
    │   ├── repository/client_repository.dart
    │   ├── providers/dashboard_providers.dart
    │   ├── widgets/dashboard_widgets.dart
    │   └── dashboard_screen.dart
    ├── grievance/
    │   ├── models/grievance.dart
    │   ├── repository/grievance_repository.dart
    │   ├── providers/grievance_providers.dart
    │   ├── widgets/grievance_widgets.dart
    │   └── grievance_form_screen.dart
    └── sync_queue/
        ├── providers/sync_providers.dart
        ├── widgets/sync_widgets.dart
        └── sync_queue_screen.dart

test/
├── validators_test.dart
├── sync_queue_test.dart
└── dashboard_widget_test.dart
```

---

## Tech Stack

- **Flutter / Dart** (Material 3, `const` widgets, `ListView.builder`)
- **State Management:** `flutter_riverpod`
- **Local Storage:** `sqflite` + `path`
- **Networking:** `dio`
- **Connectivity:** `connectivity_plus`
- **Media:** `image_picker`
- **Utilities:** `uuid`, `intl`
- **Testing:** `flutter_test`, `sqflite_common_ffi`

---

## Setup & Usage

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Run the App
```bash
flutter run
```

### 3. Run Static Analysis & Tests
```bash
flutter analyze
flutter test
```

Test coverage includes:
- `test/validators_test.dart` — Input validation unit tests (name, 10-digit mobile, notes).
- `test/sync_queue_test.dart` — Offline SQLite save, offline sync guard, online sync, duplicate prevention, and failure/retry recovery.
- `test/dashboard_widget_test.dart` — Client switching and live synced grievance updates on the dashboard.

### 4. Android Release Signing (JKS Keystore)
Release builds are signed using a Java Keystore (`.jks`) configured via `android/key.properties` and loaded in `android/app/build.gradle.kts`.

To generate a keystore (if setting up on a new machine):
```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `android/key.properties` (kept out of version control):
```properties
storePassword=<your-store-password>
keyPassword=<your-key-password>
keyAlias=<your-key-alias>
storeFile=<path-to-your-keystore.jks>
```

### 5. Build Optimized Release APK
R8 minification, resource shrinking, and ProGuard rules are enabled in `android/app/build.gradle.kts`.

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/debug-info
```

Generated APKs:
- `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (recommended for modern Android devices)
- `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk`
- `build/app/outputs/flutter-apk/app-x86_64-release.apk`
