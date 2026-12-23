import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/new_video_strings.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/utils/paths.dart';
import '../../../core/widgets/form_row.dart';
import '../../../core/widgets/reji_dialog.dart';
import '../../../core/widgets/reji_segments.dart';
import '../repo/new_video_provider.dart';
import '../widgets/project_summary.dart';

class NewVideoDialog extends ConsumerWidget {
  const NewVideoDialog({super.key, this.app});

  /// Preselected project.
  final AppProject? app;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(newVideoProvider(app));
    final notifier = ref.read(newVideoProvider(app).notifier);
    final brief = state.brief;

    return RejiDialog(
      title: AppStrings.newVideo,
      width: 602,
      note: NewVideoStrings.note,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: brief == null ? null : () => Navigator.pop(context, brief),
          child: const Text(NewVideoStrings.start),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          FormRow(
            label: AppStrings.project,
            child: Row(
              spacing: RejiSpace.sm,
              children: [
                Expanded(child: _PathBox(state.path)),
                OutlinedButton(
                  onPressed: notifier.pickFolder,
                  child: const Text(NewVideoStrings.pickFolder),
                ),
              ],
            ),
          ),
          ProjectSummary(state),
          FormRow(
            label: NewVideoStrings.output,
            child: RejiSegments(
              options: {for (final v in VideoOutput.values) v: v.label},
              selected: state.output,
              onSelected: notifier.setOutput,
            ),
          ),
          FormRow(
            label: AppStrings.language,
            child: RejiSegments(
              options: {for (final v in VideoLanguage.values) v: v.label},
              selected: state.language,
              onSelected: notifier.setLanguage,
            ),
          ),
          FormRow(
            label: AppStrings.narration,
            child: RejiSegments(
              options: {for (final v in Narration.values) v: v.label},
              selected: state.narration,
              onSelected: notifier.setNarration,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: RejiSpace.sm,
            children: [
              const FormLabel(NewVideoStrings.guidance),
              SizedBox(
                height: 76,
                child: TextField(
                  onChanged: notifier.setNote,
                  style: RejiText.body,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    hintText: NewVideoStrings.guidanceHint,
                    contentPadding: EdgeInsets.all(10),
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
        path == null ? NewVideoStrings.noFolder : displayPath(path!),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: RejiText.mono.copyWith(
          color: path == null ? c.textMuted : c.text,
        ),
      ),
    );
  }
}
