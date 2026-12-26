import 'package:academic_os/core/academic/academic_assistant_service.dart';
import 'package:academic_os/core/config/edunivora_identity.dart';
import 'package:academic_os/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

bool _isGreenColor(Color color) {
  final hsl = HSLColor.fromColor(color);
  return hsl.hue >= 80.0 &&
      hsl.hue <= 165.0 &&
      hsl.saturation >= 0.25 &&
      hsl.lightness >= 0.12 &&
      hsl.lightness <= 0.90;
}

void main() {
  group('EduNivora Release 1 Hygiene & Agent Smoke Checks', () {
    test(
      'AppTheme lightTheme and darkTheme contain zero green scheme tokens',
      () {
        for (final theme in [AppTheme.lightTheme(), AppTheme.darkTheme()]) {
          final s = theme.colorScheme;
          final schemeColors = <Color>[
            s.primary,
            s.onPrimary,
            s.primaryContainer,
            s.onPrimaryContainer,
            s.secondary,
            s.onSecondary,
            s.secondaryContainer,
            s.onSecondaryContainer,
            s.tertiary,
            s.onTertiary,
            s.error,
            s.onError,
            s.surface,
            s.onSurface,
          ];
          for (final c in schemeColors) {
            expect(
              _isGreenColor(c),
              isFalse,
              reason: 'Forbidden green token detected: $c',
            );
          }
        }
      },
    );

    test('Official EduNivora identity constants remain intact', () {
      expect(EdunivoraIdentity.appName, 'EduNivora');
      expect(
        EdunivoraIdentity.officialTagline,
        'The Intelligent Academic Ecosystem',
      );
    });

    test(
      'AcademicAssistantService responds deterministically offline with empty DB',
      () {
        const service = AcademicAssistantService();
        final r1 = service.buildResponse(
          input: 'ما أهم مهمة يجب أن أبدأ بها اليوم؟',
          courses: const [],
          tasks: const [],
          exams: const [],
        );
        final r2 = service.buildResponse(
          input: 'ما أهم مهمة يجب أن أبدأ بها اليوم؟',
          courses: const [],
          tasks: const [],
          exams: const [],
        );
        expect(r1.response, isNotEmpty);
        expect(r1.response, equals(r2.response));
      },
    );
  });
}
