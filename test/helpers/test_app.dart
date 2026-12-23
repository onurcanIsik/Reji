import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/l10n/l10n.dart';
import 'package:reji/core/theme/reji_theme.dart';

/// One screen with everything it needs from the app around it.
Widget testApp(Widget home) => MaterialApp(
  theme: buildRejiTheme(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

extension TestLanguage on WidgetTester {
  void useSystemLanguage(String code) {
    platformDispatcher.localesTestValue = [Locale(code)];
    addTearDown(platformDispatcher.clearLocalesTestValue);
  }
}
