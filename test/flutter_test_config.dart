import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/l10n/l10n.dart';

/// The tests read the Turkish interface unless they choose a language.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() => L10n.current = lookupAppLocalizations(const Locale('tr')));
  await testMain();
}
