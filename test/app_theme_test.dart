import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_peer_tutoring/core/theme/app_theme.dart';

void main() {
  group('app color themes', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      test('${theme.brightness.name} theme keeps key text readable', () {
        final scheme = theme.colorScheme;

        expect(
          _contrastRatio(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(scheme.onSecondary, scheme.secondary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(
            scheme.onPrimaryContainer,
            scheme.primaryContainer,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(
            scheme.onSecondaryContainer,
            scheme.secondaryContainer,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(scheme.onSurface, scheme.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(scheme.onSurfaceVariant, scheme.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(
            scheme.onSurfaceVariant,
            scheme.surfaceContainerLow,
          ),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  });
}

double _contrastRatio(Color first, Color second) {
  final firstLuminance = first.computeLuminance();
  final secondLuminance = second.computeLuminance();
  final lighter =
      firstLuminance > secondLuminance ? firstLuminance : secondLuminance;
  final darker =
      firstLuminance > secondLuminance ? secondLuminance : firstLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}
