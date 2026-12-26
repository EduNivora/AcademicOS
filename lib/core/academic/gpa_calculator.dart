import '../../domain/entities/course_entity.dart';

/// Supported university grading scales.
/// AcademicOS must never assume a single universal grading system.
enum GradingScale {
  /// Standard 4.0 GPA scale (0.0 on failing < 60%).
  scale4Standard,

  /// 5.0 GPA scale common in Saudi/regional universities (0.0 on failing < 60%).
  scale5Regional,

  /// Direct 0-100 percentage average.
  percentage100,
}

/// Configurable, pure-Dart GPA and course grade calculator.
/// All outputs are explicitly labeled as local estimates, not official transcripts.
class GpaCalculator {
  const GpaCalculator._();

  /// Computes a course's percentage score using standard 30/30/40 weighting
  /// (midterm 30%, practical/coursework 30%, final 40%).
  /// Returns `null` if the course has no recorded grades yet.
  static double? coursePercentage(CourseEntity course) {
    final mid = course.midGrade;
    final practical = course.practicalGrade;
    final finalGrade = course.finalGrade;
    if (mid == null && practical == null && finalGrade == null) {
      return null;
    }

    final double total =
        ((mid ?? 0) * 0.30) +
        ((practical ?? 0) * 0.30) +
        ((finalGrade ?? 0) * 0.40);
    return total.clamp(0.0, 100.0).toDouble();
  }

  /// Converts a 0-100 percentage into grade points for the chosen [scale].
  /// Properly returns 0.0 for failing scores (< 60%) on GPA scales.
  static double percentageToPoints(
    double percent, {
    GradingScale scale = GradingScale.scale4Standard,
  }) {
    final clamped = percent.clamp(0.0, 100.0).toDouble();
    switch (scale) {
      case GradingScale.percentage100:
        return clamped;
      case GradingScale.scale5Regional:
        if (clamped >= 95) return 5.0;
        if (clamped >= 90) return 4.75;
        if (clamped >= 85) return 4.5;
        if (clamped >= 80) return 4.0;
        if (clamped >= 75) return 3.5;
        if (clamped >= 70) return 3.0;
        if (clamped >= 65) return 2.5;
        if (clamped >= 60) return 2.0;
        return 0.0;
      case GradingScale.scale4Standard:
        if (clamped >= 95) return 4.0;
        if (clamped >= 90) return 3.75;
        if (clamped >= 85) return 3.5;
        if (clamped >= 80) return 3.25;
        if (clamped >= 75) return 3.0;
        if (clamped >= 70) return 2.75;
        if (clamped >= 65) return 2.3;
        if (clamped >= 60) return 2.0;
        return 0.0;
    }
  }

  /// Returns the maximum points for [scale].
  static double maxPoints(GradingScale scale) {
    switch (scale) {
      case GradingScale.scale4Standard:
        return 4.0;
      case GradingScale.scale5Regional:
        return 5.0;
      case GradingScale.percentage100:
        return 100.0;
    }
  }

  /// Computes credit-weighted estimated GPA across all graded courses.
  /// Returns `null` when no courses have recorded grades or total credits <= 0.
  static double? calculateWeightedGpa(
    List<CourseEntity> courses, {
    GradingScale scale = GradingScale.scale4Standard,
  }) {
    var totalWeighted = 0.0;
    var totalCredits = 0;

    for (final course in courses) {
      final percent = coursePercentage(course);
      if (percent == null) continue;
      final credits = course.creditHours ?? course.credits;
      if (credits <= 0) continue;

      totalWeighted += percentageToPoints(percent, scale: scale) * credits;
      totalCredits += credits;
    }

    if (totalCredits <= 0) return null;
    return (totalWeighted / totalCredits)
        .clamp(0.0, maxPoints(scale))
        .toDouble();
  }
}
