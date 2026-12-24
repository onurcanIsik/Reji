import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app/reji_route.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/widgets/failure_snack.dart';
import '../../../core/widgets/reji_dialog.dart';
import '../../claude/repo/claude_provider.dart';
import '../../home/repo/home_provider.dart';
import '../../production/view/production_view.dart';
import 'new_video_dialog.dart';

/// Asks for the brief, saves the project and opens the production screen.
Future<void> startVideo(
  BuildContext context,
  WidgetRef ref, {
  AppProject? app,
  VideoOutput output = VideoOutput.reel,
}) async {
  final brief = await showRejiDialog<VideoBrief>(
    context,
    NewVideoDialog(app: app, output: output),
  );
  if (brief == null || !context.mounted) return;
  final result = await ref.read(homeProvider.notifier).create(brief);
  if (!context.mounted) return;
  result.fold((failure) => showFailure(context, failure), (project) {
    ref.read(claudeProvider.notifier).resume(project.id);
    Navigator.push(context, rejiRoute<void>(ProductionView(project: project)));
  });
}
