<<<<<<< HEAD
# SeniorHub

> **Primary App:** Flutter (Android & Web) — `Source-Code/`  
> **Companion Client:** React Native + Expo + TypeScript (EAS Build ready) — `SeniorHub-Expo/`  
> **Backend API:** Modular Python FastAPI — `backend/`  
> **Database & Auth:** SQLite (offline) + Supabase PostgreSQL & Auth (RLS) — `supabase/`  
> **Package ID:** `com.example.senior_hub`  
> **Version:** `1.0.0+1`

---

## Overview

SeniorHub is an accessible, bilingual (**English & Tamil / தமிழ்**) mobile application designed to help older adults and caregivers discover government schemes, verify eligibility, track required documents, save favourite schemes, and access emergency/Medical ID information—both online and completely offline.

---

## Repository Structure

```text
.
├── Source-Code/        # Primary Flutter app (Material 3, SQLite, Supabase Auth, EN/TA)
├── SeniorHub-Expo/     # React Native + Expo + TypeScript client (EAS APK/AAB configured)
├── backend/            # Modular Python FastAPI REST API + pytest suite
├── supabase/           # PostgreSQL migration, RLS policies & bilingual seed SQL
├── apk/                # Generated Flutter release APK & AAB output folder
├── assets/             # Screenshots & documentation images
├── .agents/            # Commit progression changelog builder skill
├── setup/              # Template scaffolding & workflow docs
├── CHANGELOG.md        # Commit-by-commit progression history
└── README.md           # Project overview, setup, and release guide
```

---

## Key Features

- **Home Dashboard:** Personalized bilingual greeting, hero intro, large touch-target navigation cards (`Government Schemes`, `Eligibility Checker`, `Documents`, `Favourites`), and Emergency & Medical ID banner.
- **Government Schemes:** Reusable cards across **Pension**, **Health-Care**, **Travel**, and **Other Benefits** with multi-word bilingual search, category filters, full scheme detail pages (department, description, benefits, eligibility, conditions, required documents, copyable official links), and undoable favourites.
- **Eligibility Checker:** Interactive age and criteria screening returning `Potentially Suitable Schemes` and `May Need Extra Criteria` with clear unmet-criterion explanations.
- **Documents Checklist:** Global readiness bar + `By Document` / `By Scheme` views, synced directly with Scheme Details, with reset confirmation.
- **Favourites:** Saved schemes list with heart toggle, explicit `Remove`, `Undo` snackbar, and `Clear All` confirmation.
- **Accessibility & Language:** English ↔ Tamil (`தமிழ்`) switcher, High Contrast Mode (light & dark), adjustable text size (`100%`–`150%`) with live preview, `56dp` minimum touch targets, and screen-reader semantics.
- **Offline Storage & Cloud Sync:** Local **SQLite** (`sqflite`) persistence on mobile/desktop (Web fallback via `SharedPreferences`), plus optional **Supabase Auth & PostgreSQL** sync with Row Level Security (RLS).

---

## Environment Variables (Security Checklist)

| Layer | File | Variables | Secret? |
|---|---|---|---|
| **Flutter (`Source-Code/`)** | `.env.example` (`--dart-define`) | `SUPABASE_URL`, `SUPABASE_ANON_KEY` | **Public only** — `service_role` & `sb_secret_` are rejected at runtime |
| **Expo (`SeniorHub-Expo/`)** | `.env.example` (`.env` / EAS Env) | `EXPO_PUBLIC_APP_ENV`, `EXPO_PUBLIC_API_URL`, optional `EXPO_PUBLIC_SUPABASE_URL` & `EXPO_PUBLIC_SUPABASE_ANON_KEY` | **Public only** |
| **FastAPI (`backend/`)** | `.env.example` (`.env` gitignored) | `SENIORHUB_APP_NAME`, `SENIORHUB_APP_VERSION`, `SENIORHUB_ENVIRONMENT`, `SENIORHUB_DEBUG`, `SENIORHUB_API_PREFIX`, `SENIORHUB_CORS_ORIGINS`, `SENIORHUB_SUPABASE_URL`, `SENIORHUB_SUPABASE_ANON_KEY`, `SENIORHUB_SUPABASE_SERVICE_ROLE_KEY` | **`service_role` is server-only** |

All real `.env` / `.env.*` files (except `.env.example`) are ignored by the root `.gitignore`.

---

## Installation & Running

### 1. Flutter App (`Source-Code/`)
```powershell
cd Source-Code
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter run                                # Android device / emulator
flutter run -d chrome --web-port=8080      # Web preview

# Optional: enable Supabase cloud sign-in (PUBLIC anon/publishable key ONLY)
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```

### 2. FastAPI Backend (`backend/`) — Requires Python 3.11+
```powershell
cd backend
Copy-Item .env.example .env                # Configure CORS & optional Supabase keys
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
pytest -v
uvicorn app.main:app --reload --port 8000  # OpenAPI docs at http://localhost:8000/docs
```

### 3. Supabase Database (`supabase/`)
1. Run `supabase/migrations/20261231000001_seniorhub_schema.sql` in the SQL Editor (or `supabase db push`).
2. Run `supabase/seed.sql` to populate the 8 bilingual sample schemes, documents, and links.
3. Enable Email/Password under **Authentication → Providers**.

### 4. React Native + Expo Client (`SeniorHub-Expo/`) — Requires Node.js LTS
```powershell
cd SeniorHub-Expo
Copy-Item .env.example .env                # Set EXPO_PUBLIC_API_URL
npm install
npx expo install --fix
npm run doctor
npm run typecheck
npm start
```

---

## Android Release Builds (APK & AAB)

### A. Flutter Local Release Build (`Source-Code/`)
```powershell
cd Source-Code
flutter build apk --release
flutter build appbundle --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\senior_hub-1.0.0.apk
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\senior_hub-1.0.0.aab
```

### B. Expo EAS Cloud Build (`SeniorHub-Expo/`)
Profiles are pre-configured in `SeniorHub-Expo/eas.json`:
- `development`: internal dev-client APK (`npm run build:dev`)
- `preview`: installable Android **APK** (`npm run build:apk`)
- `production`: Play Store Android **AAB** (`npm run build:aab`)

```powershell
cd SeniorHub-Expo
npm install -g eas-cli
eas login
eas init
eas env:create --scope project --name EXPO_PUBLIC_API_URL --value https://api.yourdomain.com --environment production
npm run build:apk
npm run build:aab
```

---

## Pre-Release Requirements Checklist

- [ ] Replace placeholder package ID `com.example.senior_hub` with your unique reverse-domain ID before store submission.
- [ ] Configure a production Android upload keystore (current local Flutter release uses debug signing config).
- [ ] Replace sample schemes, departments, and `https://example.gov/...` URLs with verified official government portals.
- [ ] Configure production HTTPS backend URL (`SENIORHUB_CORS_ORIGINS` restricted to real origins; `SENIORHUB_DEBUG=false`).
- [ ] Set `EXPO_PUBLIC_API_URL` via `eas env:create` (or `--dart-define` for Flutter) with **public keys only**.
- [ ] Add custom app icon (`assets/icon.png` / adaptive icon) and store screenshots before publishing.
=======
# SeniorHub1
help elder citizens to know about government schemes
>>>>>>> 5fc5370802ddffdc45a3fa8b8492b01b91f503a9
