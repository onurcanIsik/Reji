import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/repo/settings_provider.dart';
import '../constants/app_names.dart';
import '../l10n/l10n.dart';
import '../theme/reji_theme.dart';
import 'app_shell.dart';
import 'min_size_layout.dart';

class RejiApp extends ConsumerWidget {
  const RejiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: AppNames.reji,
      debugShowCheckedModeBanner: false,
      theme: buildRejiTheme(),
      locale: ref.watch(settingsProvider.select((s) => s.locale)),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        L10n.current = context.l10n;
        return MinSizeLayout(minSize: RejiSize.minContent, child: child!);
      },
      home: const AppShell(),
    );
  }
}
