import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/security/auth_secure_storage_service.dart';
import 'data/database/database_helper.dart';
import 'data/datasources/auth_google_data_source.dart';
import 'data/datasources/auth_local_data_source.dart';
import 'data/datasources/course_local_data_source.dart';
import 'data/datasources/task_local_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/course_repository_impl.dart';
import 'data/repositories/task_repository_impl.dart';
import 'domain/usecases/auth_use_cases.dart';
import 'domain/usecases/course_use_cases.dart';
import 'domain/usecases/task_use_cases.dart';
import 'core/initializer/app_initializer.dart';
import 'core/notifications/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/localization/app_locale.dart';
import 'package:academic_os/presentation/auth/auth_gate_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final databaseHelper = DatabaseHelper.instance;
  final appInitializer = AppInitializer();

  if (!kIsWeb) {
    try {
      await NotificationService.instance.initialize();
    } catch (error, stackTrace) {
      debugPrint(
        'NotificationService initialization failed: $error\n$stackTrace',
      );
    }
  }

  try {
    await appInitializer.initialize();
  } catch (error, stackTrace) {
    debugPrint('AppInitializer failed during startup: $error\n$stackTrace');
    runApp(
      _StartupFailureApp(
        onRetry: () async {
          await databaseHelper.close();
          main();
        },
      ),
    );
    return;
  }

  final authSecureStorageService = AuthSecureStorageService();
  final authLocalDataSource = AuthLocalDataSourceImpl(authSecureStorageService);
  final authGoogleDataSource = AuthGoogleDataSourceImpl();
  final authRepository = AuthRepositoryImpl(
    authLocalDataSource,
    authGoogleDataSource,
    authSecureStorageService,
  );

  final taskLocalDataSource = TaskLocalDataSourceImpl(databaseHelper);
  final taskRepository = TaskRepositoryImpl(taskLocalDataSource);
  final taskUseCases = TaskUseCases(
    getTasks: GetTasksUseCase(taskRepository),
    getTaskById: GetTaskByIdUseCase(taskRepository),
    addTask: AddTaskUseCase(taskRepository),
    updateTask: UpdateTaskUseCase(taskRepository),
    deleteTask: DeleteTaskUseCase(taskRepository),
  );

  final courseLocalDataSource = CourseLocalDataSourceImpl(databaseHelper);
  final courseRepository = CourseRepositoryImpl(courseLocalDataSource);
  final courseUseCases = CourseUseCases(
    getCourses: GetCoursesUseCase(courseRepository),
    getCourseById: GetCourseByIdUseCase(courseRepository),
    addCourse: AddCourseUseCase(courseRepository),
    updateCourse: UpdateCourseUseCase(courseRepository),
    deleteCourse: DeleteCourseUseCase(courseRepository),
  );

  final authUseCases = AuthUseCases(
    loginWithUsername: LoginWithUsernameUseCase(authRepository),
    loginWithEmail: LoginWithEmailUseCase(authRepository),
    registerLocalUser: RegisterLocalUserUseCase(authRepository),
    registerCloudUser: RegisterCloudUserUseCase(authRepository),
    verifyEmailOtp: VerifyEmailOtpUseCase(authRepository),
    resendEmailVerificationOtp: ResendEmailVerificationOtpUseCase(
      authRepository,
    ),
    getCloudAccessToken: GetCloudAccessTokenUseCase(authRepository),
    loginWithGoogle: LoginWithGoogleUseCase(authRepository),
    loginWithCachedGoogleAccount: LoginWithCachedGoogleAccountUseCase(
      authRepository,
    ),
    isLoggedIn: IsLoggedInUseCase(authRepository),
    getCurrentUser: GetCurrentUserUseCase(authRepository),
    logout: LogoutUseCase(authRepository),
  );

  debugPrint('App initialization finished successfully');
  runApp(
    ProviderScope(
      child: MyApp(
        authUseCases: authUseCases,
        taskUseCases: taskUseCases,
        courseUseCases: courseUseCases,
      ),
    ),
  );
}

class _StartupFailureApp extends StatelessWidget {
  const _StartupFailureApp({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EduNivora',
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.storage_rounded,
                      size: 52,
                      color: AppTheme.warning,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'تعذّر تجهيز التخزين الأكاديمي',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'لم نتمكن من فتح قاعدة البيانات الدائمة. أوقفنا تشغيل '
                      'EduNivora لحماية بياناتك من الحفظ المؤقت أو الفقدان. '
                      'تحقق من مساحة التخزين ثم أعد المحاولة.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatefulWidget {
  final AuthUseCases authUseCases;
  final TaskUseCases taskUseCases;
  final CourseUseCases courseUseCases;

  const MyApp({
    super.key,
    required this.authUseCases,
    required this.taskUseCases,
    required this.courseUseCases,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static const String _languagePreferenceKey =
      'edunivora_language_is_arabic_v1';
  static const String _darkModePreferenceKey =
      'edunivora_dark_mode_v1';

  bool _isDarkMode = false;
  bool _isArabic = true;
  bool _languageChangedByUser = false;
  bool _themeChangedByUser = false;

  @override
  void initState() {
    super.initState();
    _restorePreferences();
  }

  Future<void> _restorePreferences() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedLanguage = preferences.getBool(_languagePreferenceKey);
      final savedDarkMode = preferences.getBool(_darkModePreferenceKey);
      if (!mounted) return;
      setState(() {
        if (savedLanguage != null && !_languageChangedByUser) {
          _isArabic = savedLanguage;
        }
        if (savedDarkMode != null && !_themeChangedByUser) {
          _isDarkMode = savedDarkMode;
        }
      });
    } catch (_) {
      // Preferences are optional; keep safe defaults on read failure.
    }
  }

  void _setDarkMode(bool isDarkMode) {
    _themeChangedByUser = true;
    if (_isDarkMode != isDarkMode) {
      setState(() => _isDarkMode = isDarkMode);
    }
    unawaited(_persistDarkModePreference(isDarkMode));
  }

  Future<void> _persistDarkModePreference(bool isDarkMode) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_darkModePreferenceKey, isDarkMode);
    } catch (_) {
      // A preference write failure must not prevent toggling the current UI.
    }
  }

  void _setLanguage(bool isArabic) {
    _languageChangedByUser = true;
    if (_isArabic != isArabic) {
      setState(() => _isArabic = isArabic);
    }
    unawaited(_persistLanguagePreference(isArabic));
  }

  Future<void> _persistLanguagePreference(bool isArabic) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_languagePreferenceKey, isArabic);
    } catch (_) {
      // A preference write failure must not prevent changing the current UI.
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EduNivora',
      locale: appLocaleForLanguage(_isArabic),
      supportedLocales: const [Locale('ar', 'SA'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: appTextDirectionForLanguage(_isArabic),
          child: child ?? const SizedBox.shrink(),
        );
      },
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      home: AuthGateScreen(
        authUseCases: widget.authUseCases,
        taskUseCases: widget.taskUseCases,
        courseUseCases: widget.courseUseCases,
        isDarkMode: _isDarkMode,
        isArabic: _isArabic,
        onThemeChanged: _setDarkMode,
        onLanguageChanged: _setLanguage,
      ),
    );
  }
}
