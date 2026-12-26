import 'package:flutter/material.dart';

import '../../../core/academic/gpa_calculator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/edunivora_ui.dart';
import '../../../data/models/exam_model.dart';
import '../../../domain/entities/course_entity.dart';
import '../../../domain/entities/task_entity.dart';

/// Tab 1: Merged EduNivora Home Dashboard (4 focused blocks max).
/// Preserves the official EduBrandMark logo and enforces zero fabricated metrics.
class DashboardHomeTab extends StatelessWidget {
  final bool isArabic;
  final List<TaskEntity> tasks;
  final List<CourseEntity> courses;
  final List<ExamModel> exams;
  final String? displayName;
  final Future<void> Function() onRefresh;
  final Future<void> Function(TaskEntity task) onToggleTask;
  final VoidCallback onAddTask;
  final VoidCallback onOpenCourses;
  final VoidCallback onOpenPlanner;
  final VoidCallback onOpenFocus;
  final void Function(CourseEntity course) onOpenCourseDetail;

  const DashboardHomeTab({
    super.key,
    required this.isArabic,
    required this.tasks,
    required this.courses,
    required this.exams,
    required this.displayName,
    required this.onRefresh,
    required this.onToggleTask,
    required this.onAddTask,
    required this.onOpenCourses,
    required this.onOpenPlanner,
    required this.onOpenFocus,
    required this.onOpenCourseDetail,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pendingTasks = tasks.where((t) => !t.isCompleted).toList()
      ..sort((a, b) {
        final pa = b.priority.index.compareTo(a.priority.index);
        if (pa != 0) return pa;
        final da = a.dueDate ?? DateTime(2099);
        final db = b.dueDate ?? DateTime(2099);
        return da.compareTo(db);
      });

    final now = DateTime.now();
    final upcomingExams = exams.where((e) => e.examDate.isAfter(now)).toList()
      ..sort((a, b) => a.examDate.compareTo(b.examDate));
    final nearestExam = upcomingExams.isNotEmpty ? upcomingExams.first : null;
    final estimatedGpa = GpaCalculator.calculateWeightedGpa(
      courses,
      scale: GradingScale.scale4Standard,
    );

    final top3Tasks = pendingTasks.take(3).toList();

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          // Block 1: Next-Up Brand Hero Card (Navy -> Royal + Amber Pill)
          _buildHeroCard(
            context,
            nearestExam: nearestExam,
            topTask: top3Tasks.isNotEmpty ? top3Tasks.first : null,
          ),
          const SizedBox(height: 18),

          // Block 2: Academic Pulse KPIs (Strictly grounded — zero fake stats)
          EduSectionHeader(
            title: isArabic ? 'نبض الأداء الأكاديمي' : 'Academic Pulse',
            subtitle: isArabic
                ? 'بيانات SQLite المحلية المباشرة — بدون أرقام تقديرية مختلقة'
                : 'Live local SQLite metrics — zero fabricated fallbacks',
            icon: Icons.insights_rounded,
            accentColor: theme.colorScheme.primary,
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              _KpiTile(
                label: isArabic ? 'المعدل التقديري' : 'Estimated GPA',
                value: estimatedGpa == null
                    ? '--'
                    : '${estimatedGpa.toStringAsFixed(2)} / 4.0',
                footnote: isArabic
                    ? 'تقديري • غير رسمي'
                    : 'Estimated • Unofficial',
              ),
              _KpiTile(
                label: isArabic ? 'المهام المتبقية' : 'Pending Tasks',
                value: '${pendingTasks.length}',
                footnote: isArabic
                    ? 'من أصل ${tasks.length} مهمة'
                    : 'of ${tasks.length} total',
              ),
              _KpiTile(
                label: isArabic ? 'المواد النشطة' : 'Active Courses',
                value: '${courses.length}',
                footnote: isArabic ? 'محلي • PDF داخلي' : 'Local • PDF In-App',
              ),
              _KpiTile(
                label: isArabic ? 'أقرب اختبار' : 'Nearest Exam',
                value: nearestExam == null
                    ? '--'
                    : '${nearestExam.examDate.difference(now).inDays}d',
                footnote: nearestExam == null
                    ? (isArabic ? 'لا اختبارات قادمة' : 'No upcoming exams')
                    : nearestExam.title,
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Block 3: Top 3 Priority Tasks with 5-second Undo SnackBar
          EduSectionHeader(
            title: isArabic ? 'أهم 3 مهام اليوم' : 'Top 3 Priority Tasks',
            icon: Icons.task_alt_rounded,
            accentColor: theme.colorScheme.primary,
            trailing: TextButton(
              onPressed: onOpenPlanner,
              child: Text(isArabic ? 'كل المهام' : 'All Tasks'),
            ),
          ),
          const SizedBox(height: 8),
          if (top3Tasks.isEmpty)
            EduEmptyState(
              icon: Icons.verified_rounded,
              title: isArabic
                  ? 'لا توجد مهام عاجلة حالياً'
                  : 'No pending tasks',
              description: isArabic
                  ? 'أضف مهمتك القادمة ليتم تتبعها محلياً وتذكيرك في الوقت المناسب.'
                  : 'Add your next assignment to track deadlines offline.',
              actionLabel: isArabic ? 'إضافة مهمة جديدة' : 'Add Task',
              onAction: onAddTask,
            )
          else
            ...top3Tasks.map(
              (task) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _TaskQuickCard(
                  task: task,
                  isArabic: isArabic,
                  onToggle: () => _handleToggleWithUndo(context, task),
                ),
              ),
            ),
          const SizedBox(height: 18),

          // Block 4: Active Courses Quick Access
          EduSectionHeader(
            title: isArabic ? 'موادك الدراسية' : 'Active Courses',
            icon: Icons.menu_book_rounded,
            accentColor: theme.colorScheme.primary,
            trailing: TextButton(
              onPressed: onOpenCourses,
              child: Text(isArabic ? 'عرض الكل' : 'View All'),
            ),
          ),
          const SizedBox(height: 8),
          if (courses.isEmpty)
            EduEmptyState(
              icon: Icons.school_outlined,
              title: isArabic ? 'لم تضف مواد بعد' : 'No courses added yet',
              description: isArabic
                  ? 'أضف مقرراتك لربط ملفات PDF والمحاضرات والاختبارات بمكان واحد.'
                  : 'Add your courses to link PDFs, lectures, and exams in one place.',
              actionLabel: isArabic ? 'فتح المواد' : 'Open Courses',
              onAction: onOpenCourses,
            )
          else
            ...courses
                .take(3)
                .map(
                  (course) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: EduSurfaceCard(
                      onTap: () => onOpenCourseDetail(course),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.book_rounded,
                              color: AppTheme.primaryStrong,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  course.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${course.code.isEmpty ? 'COURSE' : course.code} • ${course.instructor.isEmpty ? (isArabic ? 'محلي' : 'Local') : course.instructor}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppTheme.textMutedLight,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: 16),
          const EduBrandFooter(),
        ],
      ),
    );
  }

  Widget _buildHeroCard(
    BuildContext context, {
    required ExamModel? nearestExam,
    required TaskEntity? topTask,
  }) {
    final greeting = displayName != null && displayName!.trim().isNotEmpty
        ? (isArabic ? 'مرحباً، $displayName' : 'Welcome, $displayName')
        : (isArabic ? 'منظومة EduNivora الأكاديمية' : 'EduNivora AcademicOS');

    final pillText = nearestExam != null
        ? (isArabic ? 'أقرب اختبار قادم' : 'Next Upcoming Exam')
        : topTask != null
        ? (isArabic ? 'الأولوية التالية' : 'Next Priority')
        : (isArabic ? 'جاهز للمذاكرة' : 'Ready to Study');

    final headline = nearestExam != null
        ? nearestExam.title
        : topTask != null
        ? topTask.title
        : greeting;

    final subline = nearestExam != null
        ? (isArabic
              ? 'الموعد: ${nearestExam.examDate.year}-${nearestExam.examDate.month.toString().padLeft(2, '0')}-${nearestExam.examDate.day.toString().padLeft(2, '0')}'
              : 'Date: ${nearestExam.examDate.year}-${nearestExam.examDate.month.toString().padLeft(2, '0')}-${nearestExam.examDate.day.toString().padLeft(2, '0')}')
        : topTask != null
        ? (topTask.courseName ??
              (isArabic
                  ? 'مهمة أكاديمية محفوظة محلياً'
                  : 'Local academic task'))
        : (isArabic
              ? 'جميع أدواتك الدراسية مترابطة وتعمل دون اتصال عبر SQLite الدائم.'
              : 'All your academic tools unified offline on permanent SQLite.');

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryStrong],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const EduBrandMark(size: 38, borderRadius: 10),
              const SizedBox(width: 10),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      pillText,
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            headline,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subline,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFDBEAFE),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: onAddTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  foregroundColor: AppTheme.primary,
                  minimumSize: const Size(44, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(Icons.add_task_rounded, size: 18),
                label: Text(isArabic ? 'مهمة جديدة' : 'New Task'),
              ),
              OutlinedButton.icon(
                onPressed: onOpenFocus,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0x55FFFFFF)),
                  minimumSize: const Size(44, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(Icons.timer_outlined, size: 18),
                label: Text(isArabic ? 'وضع التركيز' : 'Focus Mode'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleToggleWithUndo(
    BuildContext context,
    TaskEntity task,
  ) async {
    await onToggleTask(task);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        content: Text(
          isArabic
              ? 'تم تحديث حالة المهمة: ${task.title}'
              : 'Updated task: ${task.title}',
        ),
        action: SnackBarAction(
          label: isArabic ? 'تراجع' : 'Undo',
          onPressed: () {
            onToggleTask(task.copyWith(isCompleted: !task.isCompleted));
          },
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final String footnote;

  const _KpiTile({
    required this.label,
    required this.value,
    required this.footnote,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return EduSurfaceCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          Text(
            footnote,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _TaskQuickCard extends StatelessWidget {
  final TaskEntity task;
  final bool isArabic;
  final VoidCallback onToggle;

  const _TaskQuickCard({
    required this.task,
    required this.isArabic,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUrgent =
        task.priority == TaskPriority.urgent ||
        task.priority == TaskPriority.high;
    final badgeBg = isUrgent
        ? AppTheme.dangerBg
        : task.priority == TaskPriority.medium
        ? AppTheme.amberBadgeBg
        : AppTheme.infoBg;
    final badgeFg = isUrgent
        ? AppTheme.dangerText
        : task.priority == TaskPriority.medium
        ? AppTheme.amberBadgeText
        : AppTheme.infoText;

    return EduSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      borderRadius: 14,
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Checkbox(
              value: task.isCompleted,
              onChanged: (_) => onToggle(),
              activeColor: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        task.priority.label,
                        style: TextStyle(
                          color: badgeFg,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (task.courseName != null &&
                        task.courseName!.trim().isNotEmpty)
                      Text(task.courseName!, style: theme.textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
