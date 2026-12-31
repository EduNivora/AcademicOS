import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/edunivora_ui.dart';
import '../../../domain/entities/task_entity.dart';
import '../../../domain/usecases/auth_use_cases.dart';
import '../../../domain/usecases/course_use_cases.dart';
import '../../../domain/usecases/task_use_cases.dart';
import '../../schedule/weekly_schedule_screen.dart';
import '../../study_plan/study_planner_screen.dart';

enum _PlannerSegment { tasks, schedule, study }

/// Tab 3: Unified Planner Hub (Tasks | Schedule | Study Planner).
class PlannerHubTab extends StatefulWidget {
  final bool isArabic;
  final List<TaskEntity> tasks;
  final AuthUseCases authUseCases;
  final CourseUseCases courseUseCases;
  final TaskUseCases taskUseCases;
  final Future<void> Function() onRefresh;
  final Future<void> Function(TaskEntity task) onToggleTask;
  final VoidCallback onAddTask;

  const PlannerHubTab({
    super.key,
    required this.isArabic,
    required this.tasks,
    required this.authUseCases,
    required this.courseUseCases,
    required this.taskUseCases,
    required this.onRefresh,
    required this.onToggleTask,
    required this.onAddTask,
  });

  @override
  State<PlannerHubTab> createState() => _PlannerHubTabState();
}

class _PlannerHubTabState extends State<PlannerHubTab> {
  _PlannerSegment _segment = _PlannerSegment.tasks;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<_PlannerSegment>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: _PlannerSegment.tasks,
                  label: Text(widget.isArabic ? 'المهام' : 'Tasks'),
                ),
                ButtonSegment(
                  value: _PlannerSegment.schedule,
                  label: Text(widget.isArabic ? 'الجدول' : 'Schedule'),
                ),
                ButtonSegment(
                  value: _PlannerSegment.study,
                  label: Text(widget.isArabic ? 'المذاكرة' : 'Study'),
                ),
              ],
              selected: {_segment},
              onSelectionChanged: (sel) => setState(() => _segment = sel.first),
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _segment.index,
            children: [
              _buildTasksView(context),
              ScheduleScreen(authUseCases: widget.authUseCases),
              StudyPlannerScreen(
                courseUseCases: widget.courseUseCases,
                taskUseCases: widget.taskUseCases,
                onTasksChanged: widget.onRefresh,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTasksView(BuildContext context) {
    final filtered = widget.tasks.where((t) {
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return t.title.toLowerCase().contains(q) ||
          (t.courseName ?? '').toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: widget.isArabic
                        ? 'ابحث في مهامك...'
                        : 'Search tasks...',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: widget.onAddTask,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(widget.isArabic ? 'إضافة' : 'Add'),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: EduEmptyState(
                    icon: Icons.checklist_rounded,
                    title: widget.isArabic ? 'لا توجد مهام مطابقة' : 'No tasks',
                    description: widget.isArabic
                        ? 'أضف مهمة جديدة لتنظيم واجباتك ومشاريعك.'
                        : 'Add a new task to organize your coursework.',
                    actionLabel: widget.isArabic ? 'إضافة مهمة' : 'Add Task',
                    onAction: widget.onAddTask,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: widget.onRefresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final task = filtered[index];
                      final isHigh =
                          task.priority == TaskPriority.high ||
                          task.priority == TaskPriority.urgent;
                      return EduSurfaceCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        borderRadius: 14,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 44,
                              height: 44,
                              child: Checkbox(
                                value: task.isCompleted,
                                onChanged: (_) async {
                                  await widget.onToggleTask(task);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(
                                    context,
                                  ).clearSnackBars();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      duration: const Duration(seconds: 5),
                                      content: Text(
                                        widget.isArabic
                                            ? 'تم تحديث: ${task.title}'
                                            : 'Updated: ${task.title}',
                                      ),
                                      action: SnackBarAction(
                                        label: widget.isArabic
                                            ? 'تراجع'
                                            : 'Undo',
                                        onPressed: () {
                                          widget.onToggleTask(
                                            task.copyWith(
                                              isCompleted: !task.isCompleted,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      decoration: task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isHigh
                                              ? AppTheme.dangerBg
                                              : AppTheme.amberBadgeBg,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          task.priority.label,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: isHigh
                                                ? AppTheme.dangerText
                                                : AppTheme.amberBadgeText,
                                          ),
                                        ),
                                      ),
                                      if (task.courseName != null &&
                                          task.courseName!.isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            task.courseName!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
