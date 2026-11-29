# LankaQuest

**Discover the Wonders of Serendib** — A gamified Flutter mobile application for exploring Sri Lanka's cultural heritage, ancient kingdoms, landmarks, and history through interactive map challenges, quizzes, 3D/AR models, audio chronicles, and real-time multiplayer battles.

---

## Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
  - [Firebase & Firestore](#firebase--firestore)
  - [PayHere Sandbox Checkout](#payhere-sandbox-checkout)
- [Testing](#testing)
- [Documentation](#documentation)

---

## Features

### Interactive Exploration & 3D/AR Discovery
- **Sri Lanka Heritage Map**: Interactive map (`flutter_map`) with curated historical and cultural landmark pins, district details, and discovery tracking.
- **3D & AR Landmark Viewer**: Inspect 3D `.glb` models of iconic sites (Sigiriya, Jetavanaramaya, Sri Pada) directly in-app via `model_viewer_plus`.
- **Heritage Audio Chronicles**: Built-in podcast player (`audioplayers`) with bundled multi-episode MP3 series covering Sigiriya, Jetavanaramaya, Parakrama Samudraya, and Sri Pada.

### Game Modes & Learning
- **Find It**: Timed map-pinning challenges with difficulty-scaled timers and distance tolerances.
- **Identify It**: Landmark photo recognition challenges (featuring cropped-image mode on Advanced difficulty).
- **Timeline**: Chronological ordering of Sri Lankan historical events (3, 4, or 6 events depending on difficulty).
- **Kingdom Quiz**: 45-question bank across **Anuradhapura**, **Polonnaruwa**, **Kandy**, and **All Kingdoms** (5 questions per kingdom across Beginner, Intermediate, and Advanced levels) with answer explanations, atomic XP rewards, and Scholar badges.
- **Grade 11 History Quiz**: Dedicated 60-question MCQ bank aligned with the Grade 11 Sri Lankan & World History syllabus (20 Beginner, 20 Intermediate, 20 Advanced).

### Adaptive Difficulty & Onboarding
- **Starter Challenge**: A 6-activity untimed placement flow for new players that recommends a starting difficulty (**Beginner**, **Intermediate**, or **Advanced**).
- **In-App Adaptive Recommendations**: `AdaptiveAiService` tracks per-category session accuracy to suggest personalized quests and focus areas.

### Multiplayer, Social & Progression
- **Real-Time Multiplayer**: Create or join match rooms with host-selected difficulty and compete head-to-head on map challenges.
- **Progression & Quests**: Earn XP to advance through ranks (*Explorer*, *Discoverer*, *Historian*, *Scholar*, *Lanka Master*), maintain daily streaks, complete daily quests, and unlock achievement badges.
- **Social Hub**: Friends list, friend requests, in-app chat, notifications, and leaderboards.

### Conservation Fund (Sandbox)
- **Heritage Conservation Causes**: Browse conservation programs and test a native PayHere sandbox checkout flow (Android/iOS) without real charges.

---

## Tech Stack

| Layer | Technologies |
| --- | --- |
| **Framework** | Flutter (Dart SDK `^3.13.0`) |
| **State Management** | `provider`, `shared_preferences` |
| **Backend & Auth** | Firebase Core, Firebase Auth, Cloud Firestore, Google Sign-In |
| **Maps & Geolocation** | `flutter_map`, `latlong2` |
| **3D / AR** | `model_viewer_plus` |
| **Audio** | `audioplayers` |
| **Payments (Sandbox)** | `payhere_mobilesdk_flutter`, `crypto` |
| **UI & Typography** | Material Design, `google_fonts`, bundled `Poppins` font family |

---

## Project Structure

```text
lankanquest/
├── assets/
│   ├── audio/                # Bundled heritage podcast MP3 episodes
│   ├── fonts/                # Poppins font family & license
│   ├── images/               # Landmark photography & banners
│   └── models/               # 3D .glb models (sigiriya, jetavanaramaya, sri_pada)
├── config/
│   └── payhere.sandbox.example.json
├── docs/
│   ├── difficulty-and-onboarding.md
│   ├── kingdom-quiz.md
│   └── payhere-sandbox.md
├── lib/
│   ├── components/           # Reusable UI, map, startup, and navigation shell widgets
│   ├── config/               # Theme, colors, strings, Firebase options, image mappings
│   ├── data/                 # Locations, timeline events, podcasts, and quiz datasets
│   ├── models/               # Data models (user, location, quest, quiz, match, etc.)
│   ├── pages/                # Feature screens (auth, home, explore, game, ar, social, multiplayer, conservation)
│   ├── services/             # Firebase, game logic, adaptive AI, PayHere, audio, and social services
│   ├── state/                # AuthProvider state management
│   ├── utils/                # Geographic distance helpers
│   └── main.dart             # App entry point
├── scripts/                  # PowerShell runner & Firestore emulator rule test scripts
├── test/                     # Flutter unit/widget tests and golden snapshots
├── tool/                     # Developer diagnostic utilities
├── firebase.json             # Firestore rules & local emulator configuration
├── firestore.rules           # Cloud Firestore security rules
└── pubspec.yaml              # Package dependencies and asset declarations
```

---

## Getting Started

### Prerequisites

- **Flutter SDK** (Dart `^3.13.0`)
- **Android Studio / Xcode** (for Android or iOS builds and emulators)
- **Firebase CLI & Node.js** (optional, for deploying or testing `firestore.rules` locally)

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repository-url>
   cd lankanquest
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Firebase & Firestore

Firebase configuration is located in `lib/config/firebase_options.dart`, with security rules defined in `firestore.rules` and emulator settings in `firebase.json` (Firestore emulator port `8089`).

If you modify `firestore.rules`, deploy them to your Firebase project before testing live writes (such as quiz session receipts, badges, and daily quests):

```bash
firebase deploy --only firestore:rules
```

### PayHere Sandbox Checkout

The Conservation Fund checkout uses the native PayHere Flutter SDK in **sandbox mode only** (supported on Android and iOS; not supported on web or desktop).

1. Copy the example config file:
   ```powershell
   Copy-Item config/payhere.sandbox.example.json config/payhere.sandbox.local.json
   ```
2. Add your PayHere sandbox merchant credentials to `config/payhere.sandbox.local.json` (this file is Git-ignored).
3. Run using the helper script or pass `--dart-define-from-file`:
   ```powershell
   ./scripts/run-payhere-sandbox.ps1
   ```
   Or build directly:
   ```powershell
   flutter build apk --debug --dart-define-from-file=config/payhere.sandbox.local.json
   ```

> **Note:** PayHere sandbox integration is client-side only for testing; no server-side notification receiver or payment verification is implemented. See [docs/payhere-sandbox.md](docs/payhere-sandbox.md) for full details and test card numbers.

---

## Testing

### Flutter Unit & Widget Tests

Run the full Flutter test suite:
```bash
flutter test
```

Or run targeted suites:
```bash
flutter test test/kingdom_quiz_test.dart test/game_progress_test.dart
flutter test test/difficulty_test.dart
flutter test test/sandbox_checkout_test.dart
```

### Firestore Security Rules Tests

With the Firebase CLI installed, run the Firestore emulator rule verification scripts:
```bash
firebase emulators:exec --only firestore --project demo-lankaquest "node scripts/test-firestore-rules.mjs"
firebase emulators:exec --only firestore --project demo-lankaquest "node scripts/test-difficulty-rules.mjs"
firebase emulators:exec --only firestore --project demo-lankaquest "node scripts/test-kingdom-quiz-rules.mjs"
```

---

## Documentation

Additional feature and integration documentation is available in `docs/`:
- [Difficulty & Starter Challenge](docs/difficulty-and-onboarding.md)
- [Kingdom Quiz](docs/kingdom-quiz.md)
- [PayHere Sandbox Checkout](docs/payhere-sandbox.md)
