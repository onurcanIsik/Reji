import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app/editor_bar.dart';
import '../../../core/constants/edit_strings.dart';
import '../../../core/constants/export_strings.dart';
import '../../../core/constants/shot_strings.dart';
import '../../../core/failure.dart';
import '../../../core/models/project.dart';
import '../../../core/models/shot.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/failure_snack.dart';
import '../../../core/widgets/reji_segments.dart';
import '../../home/repo/home_provider.dart';
import '../repo/shots_provider.dart';
import '../repo/shots_state.dart';
import '../widgets/claude_bar.dart';
import '../widgets/shot_canvas.dart';
import '../widgets/shot_list.dart';
import '../widgets/shot_pictures.dart';
import '../widgets/shot_properties.dart';

/// Designs the images for the stores.
class ShotsView extends HookWidget {
  const ShotsView({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final line = BorderSide(color: c.line);
    final width = MediaQuery.sizeOf(context).width;
    final textFocus = useFocusNode();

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
        body: Column(
          children: [
            _TopBar(project),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 184,
                    decoration: BoxDecoration(
                      color: c.panel,
                      border: Border(right: line),
                    ),
                    child: ShotList(project.id),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            color: c.canvas,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.all(RejiSpace.xxl),
                            child: _Canvas(project.id, textFocus: textFocus),
                          ),
                        ),
                        ClaudeBar(project.id),
                      ],
                    ),
                  ),
                  Container(
                    width: max(340, width * 0.25),
                    decoration: BoxDecoration(
                      color: c.panel,
                      border: Border(left: line),
                    ),
                    child: ShotProperties(project.id, textFocus: textFocus),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Canvas extends ConsumerWidget {
  const _Canvas(this.projectId, {required this.textFocus});

  final int projectId;
  final FocusNode textFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = shotsProvider(projectId);
    final notifier = ref.read(provider.notifier);
    final state = ref.watch(provider);
    final service = ref.watch(shotServiceProvider);
    ref.listen(provider.select((s) => s.error), (_, error) {
      if (error == null) return;
      showFailure(context, ProjectFailure(error));
      notifier.clearError();
    });

    final shot = state.shot;
    if (shot == null) {
      if (!state.isLoaded) return const SizedBox.shrink();
      return SizedBox(
        width: 320,
        child: Text(
          ShotStrings.empty,
          textAlign: TextAlign.center,
          style: RejiText.body.copyWith(color: context.reji.textMuted),
        ),
      );
    }
    return HookBuilder(
      builder: (_) => ShotCanvas(
        shot: shot,
        size: state.size,
        pictures: useShotPictures(service, projectId, shot, state.media),
        selected: state.layer,
        onSelect: notifier.selectLayer,
        onStart: notifier.remember,
        onChanged: notifier.changeLayer,
        onDelete: notifier.deleteLayer,
        onUndo: notifier.undo,
        // The field appears together with the selection.
        onEditText: () => WidgetsBinding.instance.addPostFrameCallback(
          (_) => textFocus.requestFocus(),
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar(this.project);

  final Project project;

  Future<void> _export(
    BuildContext context,
    WidgetRef ref, {
    required bool isAll,
  }) async {
    final provider = shotsProvider(project.id);
    final ShotsState(:all, :sizes) = ref.read(provider);
    final count = (isAll ? all.length : 1) * sizes.length;
    final folder = await ref.read(provider.notifier).export(isAll: isAll);
    if (folder == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ShotStrings.exported(count)),
        action: SnackBarAction(
          label: ExportStrings.showInFinder,
          onPressed: () => unawaited(Process.run('open', [folder])),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = shotsProvider(project.id);
    final notifier = ref.read(provider.notifier);
    final state = ref.watch(provider);
    final canExport = state.shot != null && !state.isExporting;

    return EditorBar(
      title: project.title,
      subtitle: ShotStrings.title,
      actions: [
        IconButton(
          tooltip: EditStrings.undo,
          onPressed: state.history.isEmpty ? null : notifier.undo,
          icon: const Icon(Icons.undo),
        ),
        if (state.isBilingual)
          RejiSegments(
            options: {
              for (final l in [VideoLanguage.tr, VideoLanguage.en]) l: l.label,
            },
            selected: state.language,
            onSelected: notifier.setLanguage,
          ),
        if (state.sizes.length > 1)
          RejiSegments(
            options: {for (final size in ShotSize.values) size: size.label},
            selected: state.size,
            onSelected: notifier.setSize,
          ),
        OutlinedButton(
          onPressed: canExport
              ? () => _export(context, ref, isAll: false)
              : null,
          child: const Text(ShotStrings.exportOne),
        ),
        FilledButton(
          onPressed: canExport
              ? () => _export(context, ref, isAll: true)
              : null,
          child: Text(
            state.isExporting ? ShotStrings.exporting : ShotStrings.exportAll,
          ),
        ),
      ],
    );
  }
}
