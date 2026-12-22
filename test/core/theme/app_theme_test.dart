import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/theme/app_colors.dart';
import 'package:reji/core/theme/app_theme.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    test('$name theme meets WCAG AA contrast', () {
      final c = theme.extension<AppColors>()!;
      final pairs = {
        for (final bg in [c.background, c.surface, c.surfaceAlt])
          for (final fg in [
            c.textPrimary,
            c.textSecondary,
            c.primary,
            c.success,
            c.warning,
            c.danger,
          ])
            (fg, bg),
        (c.onPrimary, c.primary),
        (c.onDanger, c.danger),
        for (final track in [c.videoTrack, c.textTrack, c.transitionTrack])
          (c.onTrack, track),
      };
      for (final (fg, bg) in pairs) {
        expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: '$fg/$bg');
      }
    });
  }
}
