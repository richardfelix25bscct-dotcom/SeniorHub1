# SeniorHub-Expo (Optional Minimal Config)

Minimal React Native + Expo + TypeScript configuration mirroring the primary Flutter app in `../Source-Code/`.
The primary, tested SeniorHub implementation remains in `../Source-Code/` (Flutter `3.50.3` / Dart `3.14.3`).

## Status

- **Config & shell only:** No packages are installed yet because **Node.js / npm is not installed on this machine**.
- **Lean dependencies:** Only core Expo (`expo`, `expo-status-bar`), React/React Native, `react-native-safe-area-context`, and `@react-native-async-storage/async-storage` (offline-first equivalent of `shared_preferences`). No extra UI, navigation, or icon packages added.

## Setup Once Node.js LTS Is Installed

```powershell
cd SeniorHub-Expo
npm install
npx expo install --fix     # Align exact SDK 58 pinned peer versions
npx expo-doctor
npm run typecheck
npm start
```

## Optional Web Support (Only If Needed)

```powershell
npx expo install react-native-web react-dom
npm run web
```

## Structure Mirror (`Source-Code/lib/` → `src/`)

- `src/theme/appTheme.ts` — mirrors `lib/theme/app_theme.dart`
- `src/core/`, `src/models/`, `src/services/`, `src/hooks/`, `src/components/`, `src/screens/` — add as features are ported
