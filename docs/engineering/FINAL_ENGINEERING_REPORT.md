# Final Engineering Report — EduNivora AcademicOS

**Project**: EduNivora — AcademicOS (`academic_os` `v1.0.0+2`)  
**Repository Snapshot**: `AcademicOS-main.zip`  
**Execution Mode**: Multi-Agent Parallel Engineering Audit + Local Transformation Pass  
**Verification Standard**: Radical honesty — only commands actually executed in this environment are reported as passed.

---

## 1. الحالة الأصلية للمشروع (Baseline State)
- **الحجم الفعلي**: 107 ملفات Dart في `lib/` (28,185 سطراً)، و40 ملف اختبار (`194` حالة اختبار في `test/` و`integration_test/`)، و18 وثيقة في `docs/`، و14 ملفاً للخلفية في `backend/neon/`.
- **البيئة المستكشفة**: بيئة التنفيذ تحتوي على `node v18.20.4` و`python3` و`git` و`java`، ولا تحتوي على `flutter` أو `dart` أو `gradle` أو `adb` أو `node_modules`.
- **سجلات قديمة**: ملف `analysis_log.txt` (103 ملاحظات بصيغة UTF-16LE) يعود للقطة سابقة على Windows؛ تبيّن بالفحص المباشر أن أخطاء `.withOpacity` و`Map<String, dynamic>` كانت قد أُصلحت في التزامات لاحقة، بينما ظلت 3 ملفات يتيمة بلا أي استيراد.

## 2. نتائج التحليل (Multi-Agent Audit Results)
- **المنتج وتجربة المستخدم**:
  - شاشة الاختبارات `ExamPlanScreen` (602 سطر) كانت موجودة بالكامل لكنها **معزولة تماماً (0 استيرادات)** وغير قابلة للوصول من التطبيق.
  - 20 شاشة نشطة لا تدعم تبديل اللغة الإنجليزية (`isArabic`) وتحتوي على 927 سطراً بنصوص عربية ثابتة.
  - الوضع الداكن (`_isDarkMode`) لم يكن يُحفظ في `SharedPreferences` ويعود للوضع الفاتح مع كل تشغيل.
  - لوحة التحكم `home_screen.dart` كانت تعرض قيمة وهمية ثابتة `'92%'` للمعدل عند عدم وجود مقررات، كما كانت تعيد `1.0` لدرجة `0%` بدلاً من `0.0`، وبمعادلة متعارضة مع `academic_dashboard_service.dart` (`30/30/40` مقابل `33/33/33`).
- **المعمارية وجودة الكود**:
  - تضخم ملفات رئيسية (`home_screen.dart`: 3,324 سطراً، `academic_assistant_action_executor.dart`: 2,086 سطراً).
  - تشتت إدارة الحالة (Riverpod في 5 ملفات فقط مقابل 186 استدعاء `setState` في 28 ملفاً) و25 استيراداً مباشراً من `lib/data/` داخل `lib/presentation/`.
  - ملف `android/app/proguard-rules.pro` كان فارغاً رغم تفعيل `isMinifyEnabled = true` و`isShrinkResources = true`.
- **البيانات والذكاء الاصطناعي والأمن**:
  - لا توجد مفاتيح سرية مسربة في المستودع (0 نتائج).
  - تشفير كلمات المرور وPIN قوي (Argon2id + مقارنة بزمن ثابت + قفل تصاعدي)، لكن `authenticateBiometric()` لم يكن يتحقق من حالة القفل (`lockout`).
  - `LocalSummarizerService` كان يدمج السطور قبل تقسيمها، مما عطّل ميزة اكتشاف العناوين بالكامل.
  - `AcademicActionExecutor` كان يُدرج محاضرات بمدة صفرية (`end_time == start_time`).
  - الجداول الأساسية في SQLite لا تعلن قيود `FOREIGN KEY` صريحة رغم تفعيل `PRAGMA foreign_keys = ON`.

## 3. المعمارية النهائية (Target & Updated Architecture)
- الحفاظ على البنية المحلية أولاً (Local-First SQLite v14 + Guest-First) مع طبقة Neon السحابية الاختيارية (`Auth`, `Notices`, `AI`).
- توحيد حساب الدرجات والمعدل عبر محرك نقي جديد: `lib/core/academic/gpa_calculator.dart` (يدعم 4.0 و5.0 و100% دون فرض نظام جامعي واحد).
- دعم تهيئة روابط الخلفية عبر `--dart-define` في `EdunivoraApiConfig` مع الإبقاء على الروابط الحالية كقيم افتراضية.

## 4. الوظائف التي تم استكمالها (Completed Features)
1. **إتاحة وحدة الاختبارات**: ربط `ExamPlanScreen` داخل القائمة الجانبية في `home_screen.dart`.
2. **حفظ تفضيل الثيم**: حفظ واستعادة `_isDarkMode` عبر `SharedPreferences` (`edunivora_dark_mode_v1`) في `lib/main.dart`.
3. **إعداد قواعد R8/ProGuard**: إضافة قواعد الاحتفاظ الأساسية في `android/app/proguard-rules.pro`.
4. **استكمال التوثيق الهندسي**: إنشاء 17 وثيقة هندسية متوافقة مع الكود الفعلي داخل `docs/engineering/`.

## 5. الوظائف التي تم تطويرها (Newly Developed)
1. **`lib/core/academic/gpa_calculator.dart`**: محرك حساب معدل تراكمي متعدد الأنظمة (`scale4Standard`, `scale5Regional`, `percentage100`) يعيد `null` للمقررات غير المرصودة و`0.0` للرسوب (`< 60%`).
2. **`test/gpa_calculator_test.dart`**: اختبارات وحدة تغطي المقررات الفارغة وعتبة الرسوب والمعدل الموزون بالساعات المعتمدة.

## 6. الواجهات التي أعيد تصميمها/تحديثها (UI & Theme Updates)
- تحديث `lib/core/theme/app_theme.dart` لمطابقة الهوية البصرية المعتمدة: أزرق داكن/ملكي (`#0F2958` / `#1E3A8A`) + كهرماني/برتقالي (`#E5850A` / `#D97706`) على خلفية فاتحة بيضاء (`#FFFFFF`) مع استبدال الأخضر `#10B981` بدرجة `#0284C7`.
- إزالة العرض الوهمي `'92%'` في بطاقة المعدل داخل `home_screen.dart` واستبداله بـ `'--'` عند عدم وجود درجات أو `'X.XX / 4.0'` عند توفرها.
- تحديث هوية `windows/runner/Runner.rc` من `com.example` / `academic_os` إلى `EduNivora` / `EduNivora AcademicOS`.

## 7. التغييرات في قاعدة البيانات (Database Changes)
- لم تُجرَ أي عمليات حذف أو إعادة إنشاء لقاعدة البيانات (التزاماً بقاعدة عدم التدمير).
- توثيق خطة ترحيل Schema v15 في `docs/engineering/DATABASE_DESIGN.md` لإضافة قيود `FOREIGN KEY` وتبديل `ConflictAlgorithm.replace` إلى `abort` وربط `term_id`.

## 8. التغييرات الأمنية (Security Hardening)
1. إغلاق ثغرة تجاوز قفل PIN عبر البصمة في `lib/core/security/app_lock_service.dart` وتشديد فحص بادئة `argon2id$`.
2. تفعيل `AndroidOptions(encryptedSharedPreferences: true)` صراحة في `secure_storage_service.dart` و`auth_secure_storage_service.dart`.
3. إضافة تحديث إجباري لذاكرة JWKS عند دوران المفاتيح (`kid` غير معروف) في `backend/neon/functions/ai/app.mjs` وفصل `GEMINI_MODEL` كمتغير بيئي.
4. إضافة حاجز حجم طلب (`64 KB` -> `413 payload_too_large`) في `backend/neon/functions/notices/app.mjs`.

## 9. الاختبارات التي نُفذت فعلياً (Executed Tests & Evidence)
- `npm run check`: **PASS (Exit 0)** — فحص الصياغة لجميع ملفات Neon Functions الـ 6.
- `node --test backend/neon/functions/ai/app.test.mjs`: **PASS (20/20 passed, 0 failed, 227.6ms)**.
- فحص الاستيرادات النسبية والترميز عبر Python لجميع الملفات الـ 12 المعدّلة والمضافة: **PASS (0 أخطاء)**.
- فحص تسريب الأسرار عبر كامل المستودع: **PASS (0 تسريبات)**.

## 10. نتائج البناء والتشغيل (Build & Run Status)
- **غير متحقق داخل بيئة الخادم (Env Blocker)**: لم تُنفذ أوامر `flutter analyze` أو `flutter test` أو `flutter build apk --release` لعدم تثبيت `flutter`/`dart` في بيئة التشغيل الحالية، ولم تُنفذ اختبارات `notices/*.test.mjs` لعدم تثبيت `node_modules` (`hono`, `jose`).

## 11. المشكلات التي عولجت (Resolved Issues)
- العرض الوهمي `'92%'` للمعدل وخطأ إرجاع `1.0` عند `0%` وتعارض معادلة الدرجات بين الشاشة الرئيسية وخدمة التحليل.
- عزل شاشة `ExamPlanScreen` وعدم حفظ الوضع الداكن.
- تعطّل اكتشاف العناوين في `LocalSummarizerService` وخطأ المحاضرات ذات المدة الصفرية في `AcademicActionExecutor`.
- تجاوز قفل PIN بالبصمة وغياب `encryptedSharedPreferences` وفراغ `proguard-rules.pro` ووجود 3 ملفات يتيمة مكررة وتعارض `min_sdk_android` (`21` مقابل `24`).

## 12. المشكلات التي ما زالت موجودة (Remaining Issues)
- تعريب/ترجمة 20 شاشة إلى الإنجليزية عبر `gen_l10n` وإصلاح 45 موضع `EdgeInsets` فيزيائي.
- تفكيك `home_screen.dart` (3,311 سطراً) و`academic_assistant_action_executor.dart` (2,086 سطراً).
- فحص حقل `banned` للمستخدم في `backend/neon/functions/ai/app.mjs` وتحديد معدل طلبات الزوار في `notices/app.mjs`.
- تطبيق ترحيل SQLite v15 للقيود المرجعية وتطبيق ترحيل Neon `0003_ai_usage_windows.sql` على قاعدة الإنتاج.
- تشفير SQLite في حالة السكون (مؤجل للإصدار 2 بقرار موثق).

## 13. الملفات الرئيسية التي تغيرت (Changed Files)
- **أُضيفت**: `lib/core/academic/gpa_calculator.dart`, `test/gpa_calculator_test.dart`, `docs/engineering/*` (17 وثيقة).
- **عُدّلت**: `lib/core/theme/app_theme.dart`, `lib/main.dart`, `lib/presentation/home/home_screen.dart`, `lib/core/academic/academic_dashboard_service.dart`, `lib/core/services/local_summarizer_service.dart`, `lib/domain/ai/academic_action_executor.dart`, `lib/core/security/app_lock_service.dart`, `lib/core/security/secure_storage_service.dart`, `lib/core/security/auth_secure_storage_service.dart`, `lib/core/config/edunivora_api_config.dart`, `backend/neon/functions/ai/app.mjs`, `backend/neon/functions/notices/app.mjs`, `android/app/proguard-rules.pro`, `pubspec.yaml`, `windows/runner/Runner.rc`.
- **حُذفت (يتيمة 0 استيراد)**: `lib/presentation/tasks/add_task_screen.dart`, `lib/presentation/courses/document_viewer_screen.dart`, `lib/presentation/courses/widgets/course_materials_tab.dart`.

## 14. الاعتماديات الجديدة وأسباب إضافتها
- **0 اعتماديات جديدة** — تم تنفيذ جميع الإصلاحات والمحركات باستخدام Dart/Flutter وNode.js القياسيين حفاظاً على سياسة صفر تكلفة وصغر حجم الحزمة.

## 15. طريقة تشغيل المشروع محلياً
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## 16. طريقة إنشاء الإصدار (Release Build)
```bash
# بعد ضبط ANDROID_KEYSTORE_PATH و ANDROID_KEYSTORE_PASSWORD و ANDROID_KEY_ALIAS و ANDROID_KEY_PASSWORD
flutter build appbundle --release
# أو
flutter build apk --release
```

## 17. القيود التقنية المتبقية
- غياب Flutter/Dart SDK وAndroid SDK عن بيئة الحوسبة السحابية الحالية يمنع توقيع أو تجميع APK هنا؛ يلزم تشغيل التحقق والبناء على جهازك المحلي.
- النسخ الاحتياطي والاستعادة خارج نطاق الإصدار الأول بقرار معماري موثق في `ARCHITECTURE.md`.
