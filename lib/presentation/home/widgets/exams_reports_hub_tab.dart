import 'package:flutter/material.dart';

import '../../../core/academic/gpa_calculator.dart';
import '../../../core/widgets/edunivora_ui.dart';
import '../../../domain/entities/course_entity.dart';
import '../../../domain/usecases/course_use_cases.dart';
import '../../exam/exam_plan_screen.dart';
import '../../reports/academic_reports_screen.dart';

enum _ExamsSegment { exams, gpa, reports }

/// Tab 4: Exams, Multi-Scale Unofficial GPA, and Local Reports Hub.
class ExamsReportsHubTab extends StatefulWidget {
  final bool isArabic;
  final CourseUseCases courseUseCases;
  final List<CourseEntity> courses;

  const ExamsReportsHubTab({
    super.key,
    required this.isArabic,
    required this.courseUseCases,
    required this.courses,
  });

  @override
  State<ExamsReportsHubTab> createState() => _ExamsReportsHubTabState();
}

class _ExamsReportsHubTabState extends State<ExamsReportsHubTab> {
  _ExamsSegment _segment = _ExamsSegment.exams;
  GradingScale _scale = GradingScale.scale4Standard;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<_ExamsSegment>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: _ExamsSegment.exams,
                  label: Text(widget.isArabic ? 'الاختبارات' : 'Exams'),
                ),
                ButtonSegment(
                  value: _ExamsSegment.gpa,
                  label: Text(widget.isArabic ? 'المعدل GPA' : 'GPA'),
                ),
                ButtonSegment(
                  value: _ExamsSegment.reports,
                  label: Text(widget.isArabic ? 'التقارير' : 'Reports'),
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
              ExamPlanScreen(courseUseCases: widget.courseUseCases),
              _buildGpaView(context),
              const AcademicReportsScreen(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGpaView(BuildContext context) {
    final theme = Theme.of(context);
    final gpa = GpaCalculator.calculateWeightedGpa(
      widget.courses,
      scale: _scale,
    );
    final formatted = gpa == null
        ? '--'
        : _scale == GradingScale.percentage100
        ? '${gpa.toStringAsFixed(1)}%'
        : gpa.toStringAsFixed(2);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        EduDraftBanner(
          title: widget.isArabic
              ? 'تقديري / غير رسمي'
              : 'Estimated / Unofficial',
          message: widget.isArabic
              ? 'حسابات المعدل محلية وتقديرية فقط ولا تمثل كشف درجات رسمياً. عند غياب الدرجات يظهر (--) بدون أي أرقام مختلقة.'
              : 'GPA figures are local estimates only and not an official transcript. Ungraded courses display "--" with zero fabricated fallbacks.',
        ),
        const SizedBox(height: 12),
        EduSurfaceCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              SegmentedButton<GradingScale>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: GradingScale.scale4Standard,
                    label: Text('4.0'),
                  ),
                  ButtonSegment(
                    value: GradingScale.scale5Regional,
                    label: Text('5.0'),
                  ),
                  ButtonSegment(
                    value: GradingScale.percentage100,
                    label: Text('100%'),
                  ),
                ],
                selected: {_scale},
                onSelectionChanged: (s) => setState(() => _scale = s.first),
              ),
              const SizedBox(height: 16),
              Text(
                widget.isArabic
                    ? 'المعدل التراكمي التقديري'
                    : 'Estimated Weighted GPA',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  formatted,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
