# EduNivora AcademicOS — R8 / ProGuard Keep Rules
# Preserves reflective/JNI symbols for Flutter plugins while keeping minification enabled.

# Flutter Engine & Plugin Registrant
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
# Do not keep the entire Flutter embedding: it also retains optional Play Store deferred-component classes.
# The app does not declare deferred-components or use FlutterPlayStoreSplitApplication.
# Flutter's generated registrant and plugin consumer rules preserve the classes actually used.

# flutter_secure_storage & Tink / AndroidX Security
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class com.google.crypto.tink.** { *; }

# local_auth & AndroidX Biometric
-keep class io.flutter.plugins.localauth.** { *; }
-keep class androidx.biometric.** { *; }

# sqflite / SQLite JNI
-keep class com.tekartik.sqflite.** { *; }

# pdfx / PdfRenderer
-keep class io.scer.pdfx.** { *; }

# flutter_local_notifications (GSON/reflection for scheduled payloads)
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.** { *; }

# Google Sign-In
-keep class com.google.android.gms.auth.** { *; }
