import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/theme/reji_theme.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('text colors meet WCAG AA contrast', () {
    final c = buildRejiTheme().extension<RejiColors>()!;
    final pairs = {
      for (final bg in [c.window, c.panel, c.field, c.raised])
        for (final fg in [c.text, c.textSoft, c.textLabel, c.textMuted])
          (fg, bg),
      (c.onAccent, c.accent),
      for (final clip in [
        c.clipVideo,
        c.clipText,
        c.clipTransition,
        c.clipNarration,
        c.clipMusic,
      ])
        (c.onClip, clip),
    };
    for (final (fg, bg) in pairs) {
      expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: '$fg/$bg');
    }
  });

  test('theme fonts are bundled', () async {
    final manifest = jsonDecode(
      await rootBundle.loadString('FontManifest.json'),
    );
    final families = [for (final font in manifest as List) font['family']];
    expect(families, containsAll([RejiText.sans, RejiText.monoFamily]));
  });
}
