# Performance & Reliability Report

## 1. Static Performance Findings
- **Good**: `course_materials` uses lazy BLOB reads; SQLite uses WAL mode; AI responses have 35s upstream timeout and strict 20,000-char context caps.
- **Bottlenecks Identified**:
  1. `home_screen.dart` (3,311L) triggers broad `setState()` rebuilds (17 calls) across the entire dashboard tree. Extracting `ConsumerWidget` sections will isolate rebuilds.
  2. `android/gradle.properties` retains legacy `android.enableJetifier=true`, adding unnecessary build overhead on pure AndroidX dependencies.
  3. **Fixed**: `android/app/proguard-rules.pro` was empty despite `isMinifyEnabled = true`; scoped keep rules are now added to prevent R8 runtime crashes.

## 2. Runtime Benchmarks
- Cold startup time, frame jank, RAM footprint, and release APK size are **UNVERIFIED** (require physical Android device/emulator with `flutter run --profile` and `flutter build apk --analyze-size`).
