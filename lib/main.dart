import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:window_manager/window_manager.dart';

import 'core/app/reji_app.dart';
import 'core/constants/app_strings.dart';
import 'features/claude/repo/claude_provider.dart';
import 'features/export/services/render_service.dart';
import 'features/production/repo/production_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  WindowManager.instance.getCurrent()?.title = AppStrings.appName;
  final container = ProviderContainer();
  AppLifecycleListener(
    onExitRequested: () async {
      container.read(claudeProvider.notifier).stopAll();
      container.read(renderServiceProvider).stopAll();
      container.read(naturalVoiceServiceProvider).stop();
      return AppExitResponse.exit;
    },
  );
  unawaited(container.read(claudeProvider.notifier).start());
  runApp(
    UncontrolledProviderScope(container: container, child: const RejiApp()),
  );
}
