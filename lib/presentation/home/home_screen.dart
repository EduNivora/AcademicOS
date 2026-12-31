import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/edunivora_identity.dart';
import '../../core/security/app_lock_service.dart';
import '../../core/security/auth_secure_storage_service.dart';
import '../../core/security/local_auth_service.dart';
import '../../core/widgets/edunivora_ui.dart';
import '../../data/database/database_helper.dart';
import '../../data/models/exam_model.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth_use_cases.dart';
import '../../domain/usecases/course_use_cases.dart';
import '../../domain/usecases/task_use_cases.dart';
import '../../providers/task_providers.dart';
import '../admin/admin_announcements_screen.dart';
import '../ai_assistant/academic_ai_screen.dart';
import '../announcements/announcements_screen.dart';
import '../auth/pin_lock_screen.dart';
import '../course/course_detail_screen.dart';
import '../course/course_list_screen.dart';
import '../focus/focus_timer_screen.dart';
import '../settings/settings_screen.dart';
import '../task/add_edit_task_screen.dart';
import 'widgets/dashboard_home_tab.dart';
import 'widgets/exams_reports_hub_tab.dart';
import 'widgets/planner_hub_tab.dart';

/// EduNivora — AcademicOS Release 1 Final Root Shell.
///
/// Features:
/// - Curved Navy-Royal glassmorphic top header with official EduBrandMark logo
/// - Complete project Side Drawer (الأكاديمية، الإنتاجية والأدوات الذكية، الحساب، النظام والدعم)
/// - Fixed 72dp 5-Tab Bottom NavigationBar (الرئيسية، المواد، المخطط، الاختبارات، المساعد)
/// - Dedicated Personal Academic Agent 5th tab, completely separated from standalone SettingsScreen
class HomeScreen extends ConsumerWidget {
  final TaskUseCases taskUseCases;
  final CourseUseCases courseUseCases;
  final AuthUseCases authUseCases;
  final bool isDarkMode;
  final bool isArabic;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<bool> onLanguageChanged;

  const HomeScreen({
    super.key,
    required this.taskUseCases,
    required this.courseUseCases,
    required this.authUseCases,
    required this.isDarkMode,
    required this.isArabic,
    required this.onThemeChanged,
    required this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskState = ref.watch(taskListProvider);
    final taskNotifier = ref.read(taskListProvider.notifier);

    return _AcademicShellFinal(
      taskUseCases: taskUseCases,
      courseUseCases: courseUseCases,
      authUseCases: authUseCases,
      isDarkMode: isDarkMode,
      isArabic: isArabic,
      onThemeChanged: onThemeChanged,
      onLanguageChanged: onLanguageChanged,
      taskState: taskState,
      onRefreshTasks: taskNotifier.loadTasks,
      onToggleCompletion: taskNotifier.toggleCompletion,
    );
  }
}

class _AcademicShellFinal extends StatefulWidget {
  final TaskUseCases taskUseCases;
  final CourseUseCases courseUseCases;
  final AuthUseCases authUseCases;
  final bool isDarkMode;
  final bool isArabic;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<bool> onLanguageChanged;
  final TaskListState taskState;
  final Future<void> Function() onRefreshTasks;
  final Future<void> Function(TaskEntity task) onToggleCompletion;

  const _AcademicShellFinal({
    required this.taskUseCases,
    required this.courseUseCases,
    required this.authUseCases,
    required this.isDarkMode,
    required this.isArabic,
    required this.onThemeChanged,
    required this.onLanguageChanged,
    required this.taskState,
    required this.onRefreshTasks,
    required this.onToggleCompletion,
  });

  @override
  State<_AcademicShellFinal> createState() => _AcademicShellFinalState();
}

class _AcademicShellFinalState extends State<_AcademicShellFinal> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedTab = 0;
  bool _isAppLocked = false;

  late final AppLockService _appLockService;
  UserEntity? _currentUser;
  List<CourseEntity> _courses = const [];
  List<ExamModel> _exams = const [];

  @override
  void initState() {
    super.initState();
    _appLockService = AppLockService(
      AuthSecureStorageService(),
      LocalAuthService(),
    );
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final shouldLock = await _appLockService.shouldLockApp();
    if (mounted && shouldLock) {
      setState(() => _isAppLocked = true);
    }
    await _loadAllData();
  }

  Future<void> _loadAllData() async {
    await widget.onRefreshTasks();
    try {
      final results = await Future.wait<dynamic>([
        widget.authUseCases.getCurrentUser(),
        widget.courseUseCases.getCourses(),
        DatabaseHelper.instance.getExams(),
      ]);
      if (!mounted) return;
      setState(() {
        _currentUser = results[0] as UserEntity?;
        _courses = results[1] as List<CourseEntity>;
        _exams = results[2] as List<ExamModel>;
      });
    } catch (e) {
      debugPrint('AcademicShellFinal._loadAllData error: $e');
    }
  }

  Future<void> _openAddTask() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditTaskScreen(
          useCases: widget.taskUseCases,
          courseUseCases: widget.courseUseCases,
        ),
      ),
    );
    if (created == true) {
      await _loadAllData();
    }
  }

  void _openAnnouncements() {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => AnnouncementsScreen(authUseCases: widget.authUseCases),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          isDarkMode: widget.isDarkMode,
          onThemeChanged: widget.onThemeChanged,
          isArabic: widget.isArabic,
          onLanguageChanged: widget.onLanguageChanged,
          appLockService: _appLockService,
          onDataCleared: _loadAllData,
        ),
      ),
    );
  }

  void _openFocusMode() {
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute(builder: (_) => const FocusTimerScreen()));
  }

  void _openAdminAnnouncements() {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) =>
            AdminAnnouncementsScreen(authUseCases: widget.authUseCases),
      ),
    );
  }

  void _openProfileSummary() {
    final ar = widget.isArabic;
    final name =
        _currentUser?.displayName ??
        _currentUser?.username ??
        (ar ? 'طالب EduNivora' : 'EduNivora Student');
    final email = _currentUser?.email ?? EdunivoraIdentity.officialTagline;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFFE5850A),
                    foregroundColor: const Color(0xFF0F2958),
                    child: Text(
                      name.isNotEmpty
                          ? name.characters.first.toUpperCase()
                          : 'E',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(sheetContext).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(sheetContext).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _openSettings();
                },
                icon: const Icon(Icons.settings_outlined),
                label: Text(
                  ar ? 'فتح الإعدادات والأمان' : 'Open Settings & Security',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final ar = widget.isArabic;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(ar ? 'تسجيل الخروج' : 'Sign Out'),
        content: Text(
          ar
              ? 'هل تريد تسجيل الخروج من الجلسة الحالية مع بقاء بياناتك المحلية محفوظة؟'
              : 'Sign out of the current session while keeping your local SQLite data intact?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(ar ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(ar ? 'تأكيد الخروج' : 'Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.authUseCases.logout();
      if (mounted) {
        await _loadAllData();
      }
    }
  }

  String _tabTitle(int index) {
    final ar = widget.isArabic;
    switch (index) {
      case 0:
        return EdunivoraIdentity.appName;
      case 1:
        return ar ? 'المواد والمستندات' : 'Courses & Docs';
      case 2:
        return ar ? 'المخطط الأكاديمي' : 'Academic Planner';
      case 3:
        return ar ? 'الاختبارات والمعدل' : 'Exams & GPA';
      case 4:
      default:
        return ar ? 'المساعد الأكاديمي' : 'Academic Assistant';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isAppLocked) {
      return PinLockScreen(
        appLockService: _appLockService,
        onVerified: () async {
          await _appLockService.updateLastActive();
          if (!mounted) return;
          setState(() => _isAppLocked = false);
        },
      );
    }

    final ar = widget.isArabic;
    final theme = Theme.of(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final displayName = _currentUser?.displayName ?? _currentUser?.username;

    return PopScope(
      canPop:
          _selectedTab == 0 &&
          !(_scaffoldKey.currentState?.isDrawerOpen ?? false),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
          _scaffoldKey.currentState!.closeDrawer();
        } else if (_selectedTab != 0) {
          setState(() => _selectedTab = 0);
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        extendBody: false,
        drawer: _EduSideDrawer(
          isArabic: ar,
          displayName: displayName,
          email: _currentUser?.email,
          isAdmin: _currentUser?.isAdmin == true,
          selectedTab: _selectedTab,
          onSelectTab: (idx) {
            Navigator.pop(context);
            setState(() => _selectedTab = idx);
          },
          onOpenFocus: () {
            Navigator.pop(context);
            _openFocusMode();
          },
          onOpenAnnouncements: () {
            Navigator.pop(context);
            _openAnnouncements();
          },
          onOpenProfile: () {
            Navigator.pop(context);
            _openProfileSummary();
          },
          onOpenSettings: () {
            Navigator.pop(context);
            _openSettings();
          },
          onOpenAdmin: () {
            Navigator.pop(context);
            _openAdminAnnouncements();
          },
          onLogout: () {
            Navigator.pop(context);
            _confirmLogout();
          },
        ),
        body: Column(
          children: [
            _CurvedGlassHeader(
              title: _tabTitle(_selectedTab),
              subtitle: EdunivoraIdentity.officialTagline,
              displayName:
                  displayName ?? (ar ? 'طالب EduNivora' : 'EduNivora Student'),
              compact: keyboardOpen && _selectedTab == 4,
              isArabic: ar,
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onBellTap: _openAnnouncements,
              onSettingsTap: _openSettings,
              onProfileTap: _openProfileSummary,
            ),
            Expanded(
              child: IndexedStack(
                index: _selectedTab,
                children: [
                  DashboardHomeTab(
                    isArabic: ar,
                    tasks: widget.taskState.tasks,
                    courses: _courses,
                    exams: _exams,
                    displayName: displayName,
                    onRefresh: _loadAllData,
                    onToggleTask: widget.onToggleCompletion,
                    onAddTask: _openAddTask,
                    onOpenCourses: () => setState(() => _selectedTab = 1),
                    onOpenPlanner: () => setState(() => _selectedTab = 2),
                    onOpenFocus: _openFocusMode,
                    onOpenCourseDetail: (course) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CourseDetailScreen(
                            course: course,
                            taskUseCases: widget.taskUseCases,
                            courseUseCases: widget.courseUseCases,
                          ),
                        ),
                      );
                    },
                  ),
                  CourseListScreen(
                    embedded: true,
                    courseUseCases: widget.courseUseCases,
                    taskUseCases: widget.taskUseCases,
                  ),
                  PlannerHubTab(
                    isArabic: ar,
                    tasks: widget.taskState.tasks,
                    authUseCases: widget.authUseCases,
                    courseUseCases: widget.courseUseCases,
                    taskUseCases: widget.taskUseCases,
                    onRefresh: _loadAllData,
                    onToggleTask: widget.onToggleCompletion,
                    onAddTask: _openAddTask,
                  ),
                  ExamsReportsHubTab(
                    isArabic: ar,
                    courseUseCases: widget.courseUseCases,
                    courses: _courses,
                  ),
                  AcademicAiScreen(
                    embedded: true,
                    courses: _courses,
                    tasks: widget.taskState.tasks,
                    exams: _exams,
                    authUseCases: widget.authUseCases,
                    courseUseCases: widget.courseUseCases,
                    taskUseCases: widget.taskUseCases,
                    onDataChanged: _loadAllData,
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: NavigationBar(
            height: 72,
            selectedIndex: _selectedTab,
            onDestinationSelected: (idx) => setState(() => _selectedTab = idx),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: ar ? 'الرئيسية' : 'Home',
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book_rounded),
                label: ar ? 'المواد' : 'Courses',
              ),
              NavigationDestination(
                icon: const Icon(Icons.calendar_today_outlined),
                selectedIcon: const Icon(Icons.calendar_today_rounded),
                label: ar ? 'المخطط' : 'Planner',
              ),
              NavigationDestination(
                icon: const Icon(Icons.school_outlined),
                selectedIcon: const Icon(Icons.school_rounded),
                label: ar ? 'الاختبارات' : 'Exams',
              ),
              NavigationDestination(
                icon: const Icon(Icons.auto_awesome_outlined),
                selectedIcon: const Icon(Icons.auto_awesome_rounded),
                label: ar ? 'المساعد' : 'Assistant',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurvedGlassHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String displayName;
  final bool compact;
  final bool isArabic;
  final VoidCallback onMenuTap;
  final VoidCallback onBellTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onProfileTap;

  const _CurvedGlassHeader({
    required this.title,
    required this.subtitle,
    required this.displayName,
    required this.compact,
    required this.isArabic,
    required this.onMenuTap,
    required this.onBellTap,
    required this.onSettingsTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color(0xFF0F2958), Color(0xFF1E3A8A)],
        ),
        borderRadius: BorderRadiusDirectional.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14, 8, 14, compact ? 10 : 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _GlassIconButton(
                    icon: Icons.menu_rounded,
                    tooltip: isArabic ? 'القائمة الجانبية' : 'Navigation Menu',
                    onTap: onMenuTap,
                  ),
                  const SizedBox(width: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: const EduBrandMark(size: 30, borderRadius: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  _GlassIconButton(
                    icon: Icons.notifications_none_rounded,
                    tooltip: isArabic
                        ? 'التعميمات والإشعارات'
                        : 'Announcements',
                    onTap: onBellTap,
                  ),
                  const SizedBox(width: 8),
                  _GlassIconButton(
                    icon: Icons.settings_outlined,
                    tooltip: isArabic ? 'الإعدادات' : 'Settings',
                    onTap: onSettingsTap,
                  ),
                ],
              ),
              if (!compact) ...[
                const SizedBox(height: 10),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onProfileTap,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 46),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor: const Color(0xFFE5850A),
                            foregroundColor: const Color(0xFF0F2958),
                            child: Text(
                              displayName.isNotEmpty
                                  ? displayName.characters.first.toUpperCase()
                                  : 'E',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white.withValues(alpha: 0.85),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _GlassIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        label: tooltip,
        button: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(13),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
          ),
        ),
      ),
    );
  }
}

class _EduSideDrawer extends StatelessWidget {
  final bool isArabic;
  final String? displayName;
  final String? email;
  final bool isAdmin;
  final int selectedTab;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenFocus;
  final VoidCallback onOpenAnnouncements;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenAdmin;
  final VoidCallback onLogout;

  const _EduSideDrawer({
    required this.isArabic,
    required this.displayName,
    required this.email,
    required this.isAdmin,
    required this.selectedTab,
    required this.onSelectTab,
    required this.onOpenFocus,
    required this.onOpenAnnouncements,
    required this.onOpenProfile,
    required this.onOpenSettings,
    required this.onOpenAdmin,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ar = isArabic;
    final width = (MediaQuery.sizeOf(context).width * 0.84).clamp(260.0, 320.0);

    return Drawer(
      width: width,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.horizontal(
          end: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [Color(0xFF0F2958), Color(0xFF1E3A8A)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const EduBrandMark(size: 40, borderRadius: 10),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName ?? EdunivoraIdentity.appName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email ?? EdunivoraIdentity.officialTagline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  _DrawerSectionLabel(ar ? 'الأكاديمية' : 'Academic'),
                  _DrawerItem(
                    icon: Icons.home_outlined,
                    label: ar ? 'الرئيسية' : 'Home',
                    selected: selectedTab == 0,
                    onTap: () => onSelectTab(0),
                  ),
                  _DrawerItem(
                    icon: Icons.menu_book_outlined,
                    label: ar ? 'المواد والمستندات' : 'Courses & Docs',
                    selected: selectedTab == 1,
                    onTap: () => onSelectTab(1),
                  ),
                  _DrawerItem(
                    icon: Icons.calendar_today_outlined,
                    label: ar ? 'المخطط الأكاديمي' : 'Academic Planner',
                    selected: selectedTab == 2,
                    onTap: () => onSelectTab(2),
                  ),
                  _DrawerItem(
                    icon: Icons.school_outlined,
                    label: ar ? 'الاختبارات والمعدل' : 'Exams & GPA',
                    selected: selectedTab == 3,
                    onTap: () => onSelectTab(3),
                  ),
                  _DrawerItem(
                    icon: Icons.timer_outlined,
                    label: ar ? 'وضع التركيز' : 'Focus Mode',
                    onTap: onOpenFocus,
                  ),
                  const SizedBox(height: 6),
                  _DrawerSectionLabel(
                    ar ? 'الإنتاجية والأدوات الذكية' : 'Productivity & AI',
                  ),
                  _DrawerItem(
                    icon: Icons.auto_awesome_outlined,
                    label: ar
                        ? 'المساعد الأكاديمي الذكي'
                        : 'Personal Academic Agent',
                    selected: selectedTab == 4,
                    onTap: () => onSelectTab(4),
                  ),
                  _DrawerItem(
                    icon: Icons.campaign_outlined,
                    label: ar ? 'التعميمات والإشعارات' : 'Announcements',
                    onTap: onOpenAnnouncements,
                  ),
                  const SizedBox(height: 6),
                  _DrawerSectionLabel(ar ? 'الحساب' : 'Account'),
                  _DrawerItem(
                    icon: Icons.person_outline_rounded,
                    label: ar ? 'الملف الشخصي' : 'Student Profile',
                    onTap: onOpenProfile,
                  ),
                  const SizedBox(height: 6),
                  _DrawerSectionLabel(
                    ar ? 'النظام والدعم' : 'System & Support',
                  ),
                  _DrawerItem(
                    icon: Icons.settings_outlined,
                    label: ar ? 'الإعدادات' : 'Settings',
                    onTap: onOpenSettings,
                  ),
                  if (isAdmin)
                    _DrawerItem(
                      icon: Icons.admin_panel_settings_outlined,
                      label: ar
                          ? 'إدارة التعميمات (للمشرف)'
                          : 'Admin Announcements',
                      onTap: onOpenAdmin,
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: theme.colorScheme.outlineVariant),
            ListTile(
              minTileHeight: 52,
              leading: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFDC2626),
              ),
              title: Text(
                ar ? 'تسجيل الخروج' : 'Sign Out',
                style: const TextStyle(
                  color: Color(0xFFDC2626),
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerSectionLabel extends StatelessWidget {
  final String text;
  const _DrawerSectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    this.selected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      minTileHeight: 48,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selected: selected,
      selectedTileColor: scheme.primaryContainer,
      leading: Icon(
        icon,
        color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
      ),
      title: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
        ),
      ),
      onTap: onTap,
    );
  }
}
