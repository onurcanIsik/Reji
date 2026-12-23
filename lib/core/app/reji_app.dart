import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/reji_theme.dart';
import 'app_shell.dart';
import 'min_size_layout.dart';

class RejiApp extends StatelessWidget {
  const RejiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: buildRejiTheme(),
      builder: (_, child) =>
          MinSizeLayout(minSize: RejiSize.minContent, child: child!),
      home: const AppShell(),
    );
  }
}
