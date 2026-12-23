import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reji_core/reji_core.dart';

import '../../../core/app/editor_bar.dart';
import '../../../core/app/reji_route.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/new_video_strings.dart';
import '../../../core/constants/production_strings.dart';
import '../../../core/models/production_step.dart';
import '../../../core/models/project.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/status_dot.dart';
import '../../claude/repo/claude_provider.dart';
import '../../edit/view/edit_view.dart';
import '../../shots/view/shots_view.dart';
import '../repo/production_provider.dart';
import '../repo/production_state.dart';
import '../widgets/activity_panel.dart';
import '../widgets/live_work.dart';
import '../widgets/phone_preview.dart';
import '../widgets/step_list.dart';

class ProductionView extends ConsumerWidget {
  const ProductionView({super.key, required this.project});

  final Project project;

  void _openEditor(BuildContext context) => unawaited(
    project.output == VideoOutput.storeShots
        ? Navigator.push(context, rejiRoute<void>(ShotsView(project: project)))
        : Navigator.pushReplacement(
            context,
            rejiRoute<void>(EditView(project: project)),
          ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.reji;
    final state = ref.watch(productionProvider(project.id));
    ref.listen(claudeProvider.select((s) => s.lastEdit), (_, edit) {
      if (edit?.projectId != project.id) return;
      if (ModalRoute.of(context)?.isCurrent ?? false) _openEditor(context);
    });
    final claude = ref.watch(claudeProvider);
    final notifier = ref.read(claudeProvider.notifier);
    final isRunning = claude.running.contains(project.id);
    final width = MediaQuery.sizeOf(context).width;
    final line = BorderSide(color: c.line);

    return Scaffold(
      body: Column(
        children: [
          EditorBar(
            title: project.title,
            subtitle: '${project.app}, ${project.format}',
            actions: [
              OutlinedButton(
                onPressed: () => isRunning
                    ? notifier.stop(project.id)
                    : notifier.resume(project.id),
                child: Text(
                  isRunning
                      ? ProductionStrings.stop
                      : state.isWaiting
                      ? NewVideoStrings.start
                      : AppStrings.resume,
                ),
              ),
              FilledButton(
                onPressed: () => _openEditor(context),
                child: const Text(ProductionStrings.openInEditor),
              ),
            ],
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: max(RejiSize.mediaPanel, width * 0.214),
                  decoration: BoxDecoration(
                    color: c.panel,
                    border: Border(right: line),
                  ),
                  child: StepList(state.steps),
                ),
                Expanded(
                  child: ColoredBox(
                    color: c.canvas,
                    child: Padding(
                      padding: const EdgeInsets.all(RejiSpace.lg),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          spacing: 18,
                          children: [
                            Row(
                              spacing: RejiSpace.xxl,
                              children: [
                                PhonePreview(
                                  project,
                                  clips: [
                                    for (final item in state.clips)
                                      if (item.kind == MediaKind.recording)
                                        item,
                                  ],
                                ),
                                if (isRunning)
                                  LiveWork(
                                    claude.actions[project.id] ?? const [],
                                  ),
                              ],
                            ),
                            _ProductionStatus(state, isRunning: isRunning),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: max(RejiSize.sidePanel, width * 0.249),
                  decoration: BoxDecoration(
                    color: c.panel,
                    border: Border(left: line),
                  ),
                  child: ActivityPanel(
                    activity: state.activity,
                    failure: claude.failures[project.id] ?? state.failure,
                    onSend: (text) => notifier.send(project.id, text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductionStatus extends StatelessWidget {
  const _ProductionStatus(this.state, {required this.isRunning});

  final ProductionState state;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final active = isRunning ? state.activeStep : null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: RejiSpace.sm,
      children: [
        StatusDot(switch (active?.stage) {
          ProductionStage.record => c.recording,
          null when !isRunning => c.idle,
          _ => c.working,
        }, size: 8),
        Text(
          isRunning
              ? active?.stage.title ?? ProductionStrings.working
              : state.isPaused
              ? ProductionStrings.stopped
              : ProductionStrings.yourTurn,
          style: RejiText.body,
        ),
      ],
    );
  }
}
