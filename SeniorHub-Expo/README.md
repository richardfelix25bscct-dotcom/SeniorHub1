# SeniorHub-Expo (React Native + Expo + TypeScript)

React Native + Expo + TypeScript client connected to the modular **FastAPI** backend (`../backend/`), with bilingual (`en` / `ta`) support, loading indicators, structured error messages, `Retry` controls, automatic **AsyncStorage + bundled offline fallback**, and **EAS Build** configuration for Android APK & AAB.

## FastAPI Integration

| Screen | Endpoint | Offline Fallback |
|---|---|---|
| `SchemesScreen` | `GET /api/v1/schemes?category=&q=&lang=` | Cached `AsyncStorage` list → bundled sample schemes |
| `SchemeDetailScreen` | `GET /api/v1/schemes/{id}?lang=` | Cached `AsyncStorage` detail → bundled sample detail (4xx errors surfaced directly) |
| `EligibilityScreen` | `POST /api/v1/eligibility/check` | Local rule evaluation on cached/bundled schemes (4xx validation errors surfaced directly) |

## Installation & Local Setup (Requires Node.js LTS)

```powershell
cd SeniorHub-Expo
Copy-Item .env.example .env    # Set EXPO_PUBLIC_API_URL (10.0.2.2:8000 on Android emulator)
npm install
npx expo install --fix
npm run doctor
npm run typecheck
npm start
```

## Expo EAS Build (Android APK & AAB)

Profiles are configured in `eas.json`:

| Profile | Output | Purpose | Command |
|---|---|---|---|
| `development` | APK (dev client) | Internal debugging | `npm run build:dev` |
| `preview` | **APK** (`buildType: apk`) | Direct phone install / QA testing | `npm run build:apk` |
| `production` | **AAB** (`buildType: app-bundle`) | Google Play Store submission | `npm run build:aab` |

### First-Time EAS Setup

```powershell
npm install -g eas-cli
eas login
eas init                         # Links your Expo account & writes extra.eas.projectId to app.json
eas env:create --scope project --name EXPO_PUBLIC_API_URL --value https://api.yourdomain.com --environment preview
eas env:create --scope project --name EXPO_PUBLIC_API_URL --value https://api.yourdomain.com --environment production
```

> **Note:** Replace `com.example.senior_hub` in `app.json` with your unique reverse-domain package ID before Play Store submission, and add `assets/icon.png` / `adaptive-icon.png` if using custom store branding.

> **Security:** Only public `EXPO_PUBLIC_*` variables belong in `.env` or EAS client env vars. Never put Supabase `service_role` keys, JWT secrets, or database passwords inside the mobile app.

## Project Structure

```text
SeniorHub-Expo/
├── App.tsx                       # 4-tab shell (Home, Schemes, Eligibility, Settings)
├── app.json                      # Expo app & Android release configuration
├── eas.json                      # EAS Build profiles (development / preview APK / production AAB)
├── package.json                  # Scripts & lean dependencies
├── .env.example                  # Public EXPO_PUBLIC_* template
└── src/
    ├── config/apiConfig.ts       # Base URL & timeout configuration
    ├── types/api.ts              # Strict TypeScript interfaces matching FastAPI schemas
    ├── data/offlineFallback.ts   # Bundled 8-scheme catalog & local eligibility evaluator
    ├── services/
    │   ├── offlineCache.ts       # AsyncStorage caching layer
    │   └── seniorHubApi.ts       # fetch client with timeout, error parsing & fallback
    ├── components/
    │   ├── StatusBanner.tsx      # Loading / Error / Offline banners with Retry button
    │   └── SchemeCard.tsx        # Senior-friendly reusable scheme card
    └── screens/
        ├── SchemesScreen.tsx
        ├── SchemeDetailScreen.tsx
        └── EligibilityScreen.tsx
```
