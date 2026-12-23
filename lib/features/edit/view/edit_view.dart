import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app/editor_bar.dart';
import '../../../core/app/reji_route.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/edit_strings.dart';
import '../../../core/failure.dart';
import '../../../core/models/project.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/utils/time_format.dart';
import '../../../core/widgets/failure_snack.dart';
import '../../../core/widgets/reji_dialog.dart';
import '../../../core/widgets/reji_segments.dart';
import '../../claude/repo/claude_provider.dart';
import '../../export/view/export_dialog.dart';
import '../../home/repo/home_provider.dart';
import '../../production/repo/production_provider.dart';
import '../../shots/view/shots_view.dart';
import '../repo/edit_provider.dart';
import '../repo/edit_state.dart';
import '../../production/widgets/live_work.dart';
import '../widgets/assistant_panel.dart';
import '../widgets/audio_layer.dart';
import '../widgets/claude_cursor.dart';
import '../widgets/clip_details.dart';
import '../widgets/media_panel.dart';
import '../widgets/timeline_panel.dart';
import '../widgets/transport_bar.dart';
import '../widgets/video_preview.dart';

class EditView extends HookWidget {
  const EditView({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final width = MediaQuery.sizeOf(context).width;
    final line = BorderSide(color: c.line);
    final spotKey = useMemoized(GlobalKey.new);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          unawaited(
            ProviderScope.containerOf(
              context,
              listen: false,
            ).read(homeProvider.notifier).load(),
          );
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            Column(
              children: [
                _TopBar(project),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: max(RejiSize.mediaPanel, width * 0.2),
                        decoration: BoxDecoration(
                          color: c.panel,
                          border: Border(right: line),
                        ),
                        child: _Media(project.id, spotKey: spotKey),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                color: c.canvas,
                                alignment: Alignment.center,
                                padding: const EdgeInsets.all(RejiSpace.xl),
                                child: VideoPreview(project.id),
                              ),
                            ),
                            TransportBar(project.id),
                          ],
                        ),
                      ),
                      Container(
                        width: max(RejiSize.sidePanel, width * 0.254),
                        decoration: BoxDecoration(
                          color: c.panel,
                          border: Border(left: line),
                        ),
                        child: _Assistant(project.id),
                      ),
                    ],
                  ),
                ),
                TimelinePanel(project.id, spotKey: spotKey),
              ],
            ),
            AudioLayer(project.id),
            Positioned.fill(child: ClaudeCursor(project.id, spotKey: spotKey)),
          ],
        ),
      ),
    );
  }
}

class _Media extends ConsumerWidget {
  const _Media(this.projectId, {required this.spotKey});

  final int projectId;
  final Key spotKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = editProvider(projectId);
    Future<void> import([List<String>? dropped]) async {
      final isComplete = await ref.read(provider.notifier).importMedia(dropped);
      if (!isComplete && context.mounted) {
        showFailure(context, const ProjectFailure(EditStrings.notAdded));
      }
    }

    return MediaPanel(
      ref.watch(provider.select((s) => s.media)),
      pointedName: ref.watch(
        provider.select(
          (s) => switch (s.cursor?.target) {
            MediaTarget(:final name) => name,
            _ => null,
          },
        ),
      ),
      spotKey: spotKey,
      onAdd: ref.read(provider.notifier).addToVideo,
      onImport: () => import(),
      onDrop: import,
    );
  }
}

class _Assistant extends ConsumerWidget {
  const _Assistant(this.projectId);

  final int projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = editProvider(projectId);
    final selected = ref.watch(provider.select((s) => s.selected));
    final claude = ref.watch(claudeProvider);
    final notifier = ref.read(claudeProvider.notifier);
    final failure =
        claude.failures[projectId] ??
        ref.watch(provider.select((s) => s.failure));

    final work = claude.actions[projectId]
        ?.where((action) => action.endedAt == null)
        .lastOrNull;

    return AssistantPanel(
      selected: selected,
      activity: ref.watch(
        productionProvider(projectId).select((s) => s.activity),
      ),
      failure: failure,
      isRunning: claude.running.contains(projectId),
      action:
          ref.watch(provider.select((s) => s.cursor?.action)) ??
          (work == null ? null : LiveWork.describe(work)),
      details: ClipDetails(projectId),
      onStop: () => notifier.stop(projectId),
      onSend: (message) => notifier.send(
        projectId,
        selected == null
            ? message
            : EditStrings.about(
                message,
                selected.title,
                timecode(selected.start),
                timecode(selected.end),
              ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar(this.project);

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = editProvider(project.id);
    final notifier = ref.read(provider.notifier);
    final isBilingual = ref.watch(provider.select((s) => s.isBilingual));
    final canUndo = ref.watch(provider.select((s) => s.history.isNotEmpty));
    final language = ref.watch(provider.select((s) => s.language));

    return EditorBar(
      title: project.title,
      subtitle: EditStrings.videoFormat,
      actions: [
        IconButton(
          tooltip: EditStrings.undo,
          onPressed: canUndo ? notifier.undo : null,
          icon: const Icon(Icons.undo),
        ),
        if (isBilingual)
          RejiSegments(
            options: {
              for (final l in [VideoLanguage.tr, VideoLanguage.en]) l: l.label,
            },
            selected: language,
            onSelected: notifier.setLanguage,
          ),
        OutlinedButton(
          onPressed: () => Navigator.push(
            context,
            rejiRoute<void>(ShotsView(project: project)),
          ),
          child: const Text(EditStrings.storeShots),
        ),
        FilledButton(
          onPressed: () => showRejiDialog<void>(context, ExportDialog(project)),
          child: const Text(AppStrings.export),
        ),
      ],
    );
  }
}
