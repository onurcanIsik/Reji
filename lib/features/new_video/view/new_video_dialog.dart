import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/labels.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/utils/paths.dart';
import '../../../core/widgets/form_row.dart';
import '../../../core/widgets/reji_dialog.dart';
import '../../../core/widgets/reji_segments.dart';
import '../repo/new_video_provider.dart';
import '../widgets/project_summary.dart';

class NewVideoDialog extends ConsumerWidget {
  const NewVideoDialog({super.key, this.app, this.output = VideoOutput.reel});

  /// Preselected project.
  final AppProject? app;

  /// Store screenshots alone are not a choice, they have their own screen.
  final VideoOutput output;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = newVideoProvider((app: app, output: output));
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final isVideo = output != VideoOutput.storeShots;
    final brief = state.brief;

    return RejiDialog(
      title: isVideo ? l10n.newVideo : l10n.shotsNew,
      width: 602,
      note: isVideo ? l10n.newVideoNote : l10n.shotsNewNote,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: brief == null ? null : () => Navigator.pop(context, brief),
          child: Text(l10n.newVideoStart),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          FormRow(
            label: l10n.project,
            child: Row(
              spacing: RejiSpace.sm,
              children: [
                Expanded(child: _PathBox(state.path)),
                OutlinedButton(
                  onPressed: notifier.pickFolder,
                  child: Text(l10n.newVideoPickFolder),
                ),
              ],
            ),
          ),
          ProjectSummary(state),
          if (isVideo)
            FormRow(
              label: l10n.newVideoOutput,
              child: RejiSegments(
                options: {
                  for (final v in [VideoOutput.reel, VideoOutput.both])
                    v: v.label(l10n),
                },
                selected: state.output,
                onSelected: notifier.setOutput,
              ),
            ),
          FormRow(
            label: l10n.language,
            child: RejiSegments(
              options: {for (final v in VideoLanguage.values) v: v.label},
              selected: state.language,
              onSelected: notifier.setLanguage,
            ),
          ),
          if (isVideo)
            FormRow(
              label: l10n.narration,
              child: RejiSegments(
                options: {for (final v in Narration.values) v: v.label(l10n)},
                selected: state.narration,
                onSelected: notifier.setNarration,
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: RejiSpace.sm,
            children: [
              FormLabel(l10n.newVideoGuidance),
              SizedBox(
                height: 76,
                child: TextField(
                  onChanged: notifier.setNote,
                  style: RejiText.body,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: InputDecoration(
                    hintText: isVideo
                        ? l10n.newVideoGuidanceHint
                        : l10n.shotsNewHint,
                    contentPadding: const EdgeInsets.all(10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PathBox extends StatelessWidget {
  const _PathBox(this.path);

  final String? path;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.reji;

    return Container(
      height: RejiSize.control,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: c.field,
        border: Border.all(color: c.lineField),
        borderRadius: BorderRadius.circular(RejiRadius.control),
      ),
      child: Text(
        path == null ? l10n.newVideoNoFolder : displayPath(path!),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: RejiText.mono.copyWith(
          color: path == null ? c.textMuted : c.text,
        ),
      ),
    );
  }
}
