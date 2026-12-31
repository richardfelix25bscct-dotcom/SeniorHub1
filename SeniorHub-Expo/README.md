# SeniorHub-Expo (React Native + Expo + TypeScript)

React Native + Expo + TypeScript client connected to the modular **FastAPI** backend (`../backend/`), with bilingual (`en` / `ta`) support, loading indicators, structured error messages, `Retry` controls, and automatic **AsyncStorage + bundled offline fallback**.

## FastAPI Integration

| Screen | Endpoint | Offline Fallback |
|---|---|---|
| `SchemesScreen` | `GET /api/v1/schemes?category=&q=&lang=` | Cached `AsyncStorage` list → bundled sample schemes |
| `SchemeDetailScreen` | `GET /api/v1/schemes/{id}?lang=` | Cached `AsyncStorage` detail → bundled sample detail (4xx errors surfaced directly) |
| `EligibilityScreen` | `POST /api/v1/eligibility/check` | Local rule evaluation on cached/bundled schemes (4xx validation errors surfaced directly) |

## Setup (Requires Node.js LTS)

```powershell
cd SeniorHub-Expo
Copy-Item .env.example .env    # Set EXPO_PUBLIC_API_URL (10.0.2.2:8000 on Android emulator)
npm install
npx expo install --fix
npm run typecheck
npm start
```

> **Security:** Only the public API base URL (`EXPO_PUBLIC_API_URL`) belongs in `.env`. Never put Supabase `service_role` keys or backend secrets inside the mobile app.

## Project Structure

```text
SeniorHub-Expo/
├── App.tsx                       # 4-tab shell (Home, Schemes, Eligibility, Settings)
├── .env.example                  # EXPO_PUBLIC_API_URL template
└── src/
    ├── config/apiConfig.ts       # Base URL & timeout configuration
    ├── types/api.ts              # Strict TypeScript interfaces matching FastAPI schemas
    ├── data/offlineFallback.ts   # Bundled sample schemes & local eligibility evaluator
    ├── services/
    │   ├── offlineCache.ts       # AsyncStorage caching layer
    │   └── seniorHubApi.ts       # fetch client with timeout, error envelope parsing & fallback
    ├── components/
    │   ├── StatusBanner.tsx      # Loading / Error / Offline banners with Retry button
    │   └── SchemeCard.tsx        # Senior-friendly reusable scheme card
    └── screens/
        ├── SchemesScreen.tsx
        ├── SchemeDetailScreen.tsx
        └── EligibilityScreen.tsx
```
