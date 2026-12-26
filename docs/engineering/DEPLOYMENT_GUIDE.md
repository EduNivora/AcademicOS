# Build, Verification & Release Deployment Guide

## 1. Local Flutter Verification & Android Release Build
Run from the extracted `AcademicOS-main/` directory on your local machine (Flutter `>=3.32.0`, Dart `>=3.8.0`):

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
```

### Signed Production Android Release (APK / AAB)
Set your signing environment variables (never commit keystores or passwords):
```powershell
$env:ANDROID_KEYSTORE_PATH="C:\path\to\edunivora-release.jks"
$env:ANDROID_KEYSTORE_PASSWORD="..."
$env:ANDROID_KEY_ALIAS="..."
$env:ANDROID_KEY_PASSWORD="..."
flutter build appbundle --release
# Or APK:
flutter build apk --release
```

## 2. Neon Backend Verification & Deployment (Node `>=24`)
```bash
npm ci
npm run check
npm test
npm run build:function
npm run build:ai
```
Apply migration `backend/neon/migrations/0003_ai_usage_windows.sql` to your Neon PostgreSQL branch before deploying `backend/neon/functions/ai/`.
