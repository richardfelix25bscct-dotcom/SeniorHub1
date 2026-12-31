# SeniorHub

> **Platform:** Android & Web (Flutter)  
> **Package ID:** `com.example.senior_hub`  
> **Status:** Working Offline-First MVP

---

## Description

SeniorHub is an accessible, offline-first Flutter companion app designed to help older adults and family caregivers stay on top of daily care routines.  
It brings together a calm Today dashboard, medication tracking, appointment scheduling, daily wellness check-ins, emergency contacts with a Medical ID card, and readable offline care guides.  
Built on Material 3 with high-contrast light/dark themes, large touch targets (`52dp` minimum), and adjustable text scaling (`Standard`, `Large`, `Extra Large`), SeniorHub keeps everyday navigation simple and stress-free.  
All data persists locally using `shared_preferences` so the app works reliably offline without requiring a login or backend.  
An optional 4-digit Caregiver PIN helps guard medication, appointment, and contact edits against accidental taps.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter `3.50.3`, Dart `3.14.3` |
| **UI & Design** | `material_ui: ^1.14.0` (Material 3, light/dark themes, text scaling) |
| **State Management** | `ChangeNotifier` (`SeniorHubController`) + `ListenableBuilder` |
| **Local Storage** | `shared_preferences: ^2.5.3` (JSON collections, offline-first) |
| **Testing & Quality** | `flutter_test`, `flutter analyze` (`flutter_lints: ^6.0.0`) |

---

## Key Features

- **Today Dashboard:** Greeting header, one-tap Emergency & Medical ID banner, daily medication progress bar, next due dose, daily check-in status, and next appointment.
- **Medications & Dose Logs:** Add/edit/pause/delete medications, log doses as `Taken` or `Skipped` with automatic refill count updates, and filterable dose history.
- **Care Schedule & Daily Check-In:** Upcoming/past appointments with detail view and completion controls, plus mood/energy check-ins, optional vitals (BP, blood sugar, weight), and a 7-day mood overview.
- **Help, Contacts & Care Guides:** Trusted caregiver/doctor/pharmacy contacts with one-tap copy, Medical ID card modal, and searchable offline safety/wellness guides.
- **Accessibility & Caregiver Mode:** System/Light/Dark appearance switcher, adjustable text size multiplier, editable profile/Medical ID, optional 4-digit Caregiver PIN guard, and demo data reset.

---

## Project Structure

```text
.
├── Source-Code/        # Flutter application (lib/, android/, web/, test/, pubspec.yaml)
├── apk/                # Compiled release APK/AAB output directory
├── assets/
│   └── screenshots/    # App screenshots for documentation
├── .agents/            # Commit progression changelog builder skill
├── setup/              # Template scaffolding & workflow instructions
├── CHANGELOG.md        # Commit-by-commit progression history
└── README.md           # Project overview
```

---

## Getting Started (How to Run)

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080   # Quick web preview
flutter run                              # Connected Android device / emulator
```

### Build Release APK / AAB
```powershell
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```
Copy generated files into `apk/senior_hub-1.0.0.apk` and `apk/senior_hub-1.0.0.aab`.

---

## Limitations & Future Scope

- **Current Limitations:** Offline-first single-device storage with sample seeded data; phone numbers use clipboard copy instead of direct dialer launch; no scheduled OS push notifications or cloud sync yet.
- **Future Enhancements:** Add `url_launcher` for direct `tel:`/`sms:` SOS calls, `flutter_local_notifications` for dose reminders, and backend API sync for multi-device caregiver pairing.
