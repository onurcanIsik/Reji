import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/export_strings.dart';
import '../../../core/models/project.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/utils/paths.dart';
import '../../../core/widgets/form_row.dart';
import '../../../core/widgets/reji_dialog.dart';
import '../../../core/widgets/reji_segments.dart';
import '../../../core/widgets/reji_select.dart';
import '../../../core/widgets/reji_text_field.dart';
import '../../edit/widgets/video_preview.dart';
import '../../settings/repo/settings_provider.dart';
import '../repo/export_provider.dart';
import '../repo/export_state.dart';

class ExportDialog extends ConsumerWidget {
  const ExportDialog(this.project, {super.key});

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.reji;
    final provider = exportProvider((id: project.id, title: project.title));
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final folder = ref.watch(settingsProvider.select((s) => s.outputFolder));

    return RejiDialog(
      title: AppStrings.export,
      width: 720,
      note: displayPath(folder),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(ExportStrings.backToEditor),
        ),
        if (state.isRunning)
          OutlinedButton(
            onPressed: notifier.stop,
            child: const Text(ExportStrings.stop),
          )
        else if (state.isDone)
          FilledButton(
            onPressed: notifier.reveal,
            child: const Text(ExportStrings.showInFinder),
          )
        else
          FilledButton(
            onPressed: state.isEmpty ? null : notifier.start,
            child: const Text(AppStrings.export),
          ),
      ],
      child: SizedBox(
        height: 372,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: RejiSpace.xxl,
          children: [
            SizedBox(
              width: 190,
              child: VideoPreview(project.id, showGuides: false),
            ),
            Expanded(
              child: IgnorePointer(
                ignoring: state.isRunning,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    FormRow(
                      label: ExportStrings.fileName,
                      child: RejiTextField(
                        initialValue: state.fileName,
                        onChanged: notifier.setFileName,
                      ),
                    ),
                    FormRow(
                      label: ExportStrings.resolution,
                      child: RejiSelect(
                        options: {
                          for (final r in ExportResolution.values) r: r.label,
                        },
                        selected: state.resolution,
                        onSelected: notifier.setResolution,
                      ),
                    ),
                    FormRow(
                      label: ExportStrings.frameRate,
                      child: RejiSegments(
                        options: const {
                          30: ExportStrings.fps30,
                          60: ExportStrings.fps60,
                        },
                        selected: state.fps,
                        onSelected: notifier.setFps,
                      ),
                    ),
                    if (state.isBilingual)
                      FormRow(
                        label: AppStrings.language,
                        child: RejiSegments(
                          options: {
                            for (final l in VideoLanguage.values) l: l.label,
                          },
                          selected: state.language,
                          onSelected: notifier.setLanguage,
                        ),
                      ),
                    const Spacer(),
                    if (state.error ??
                            (state.hasDraftVoice
                                ? ExportStrings.draftVoice
                                : null)
                        case final note?)
                      Text(
                        note,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: RejiText.caption.copyWith(
                          color: state.error == null ? c.working : c.recording,
                        ),
                      ),
                    if (state.files.isNotEmpty)
                      _FileList(state.files)
                    else
                      Text(
                        state.isEmpty
                            ? ExportStrings.nothing
                            : [
                                for (final l in state.languages)
                                  '${state.fileName}-${l.name}.mp4',
                                if (state.shotCount > 0)
                                  ExportStrings.shotCount(state.shotCount),
                              ].join('\n'),
                        style: RejiText.mono.copyWith(color: c.textMuted),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileList extends StatelessWidget {
  const _FileList(this.files);

  final List<ExportFile> files;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: c.window,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(RejiRadius.control),
      ),
      child: Column(
        spacing: 14,
        children: [
          for (final file in files)
            Column(
              spacing: RejiSpace.sm,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        file.name,
                        style: RejiText.mono,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(switch (file.progress) {
                      _ when file.path != null => ExportStrings.done,
                      final progress? => ExportStrings.percent(progress),
                      null => ExportStrings.queued,
                    }, style: RejiText.caption.copyWith(color: c.textMuted)),
                  ],
                ),
                LinearProgressIndicator(
                  value: file.progress ?? 0,
                  borderRadius: BorderRadius.circular(2),
                  semanticsLabel: file.name,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
