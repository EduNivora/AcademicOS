import 'package:academic_os/core/academic/gpa_calculator.dart';
import 'package:academic_os/domain/entities/course_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GpaCalculator', () {
    test('returns null when no courses have recorded grades', () {
      const course = CourseEntity(
        id: 1,
        name: 'Algorithms',
        instructor: 'Dr. Test',
        code: 'CS301',
        credits: 3,
        creditHours: 3,
      );

      expect(GpaCalculator.coursePercentage(course), isNull);
      expect(GpaCalculator.calculateWeightedGpa([course]), isNull);
      expect(GpaCalculator.calculateWeightedGpa(const []), isNull);
    });

    test('maps failing scores (< 60%) to 0.0 instead of 1.0', () {
      expect(
        GpaCalculator.percentageToPoints(0, scale: GradingScale.scale4Standard),
        0.0,
      );
      expect(
        GpaCalculator.percentageToPoints(
          55,
          scale: GradingScale.scale4Standard,
        ),
        0.0,
      );
      expect(
        GpaCalculator.percentageToPoints(
          59.9,
          scale: GradingScale.scale5Regional,
        ),
        0.0,
      );
    });

    test(
      'computes credit-weighted GPA accurately across 4.0 and 5.0 scales',
      () {
        const courseA = CourseEntity(
          id: 1,
          name: 'Data Structures',
          instructor: 'Dr. Test',
          code: 'CS201',
          credits: 4,
          creditHours: 4,
          midGrade: 95,
          practicalGrade: 95,
          finalGrade: 95,
        );
        const courseB = CourseEntity(
          id: 2,
          name: 'Operating Systems',
          instructor: 'Dr. Test',
          code: 'CS302',
          credits: 2,
          creditHours: 2,
          midGrade: 75,
          practicalGrade: 75,
          finalGrade: 75,
        );

        // 4.0 scale: (4.0 * 4 + 3.0 * 2) / 6 = 22 / 6 = 3.6667
        final gpa4 = GpaCalculator.calculateWeightedGpa([
          courseA,
          courseB,
        ], scale: GradingScale.scale4Standard);
        expect(gpa4, isNotNull);
        expect(gpa4!, closeTo(3.6667, 0.001));

        // 5.0 scale: (5.0 * 4 + 3.5 * 2) / 6 = 27 / 6 = 4.5
        final gpa5 = GpaCalculator.calculateWeightedGpa([
          courseA,
          courseB,
        ], scale: GradingScale.scale5Regional);
        expect(gpa5, isNotNull);
        expect(gpa5!, closeTo(4.5, 0.001));
      },
    );
  });
}
