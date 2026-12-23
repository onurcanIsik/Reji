import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

export '../../l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The texts for code without a [BuildContext], such as failures and prompts.
/// Widgets use `context.l10n`, which also rebuilds them.
abstract final class L10n {
  /// [RejiApp] keeps this in step with the language on the screen.
  static AppLocalizations current = lookupAppLocalizations(
    basicLocaleListResolution(
      PlatformDispatcher.instance.locales,
      AppLocalizations.supportedLocales,
    ),
  );
}
