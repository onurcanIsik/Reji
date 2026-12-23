import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/edit_strings.dart';
import '../../../core/constants/shot_strings.dart';
import '../../../core/failure.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/utils/time_format.dart';
import '../../../core/widgets/color_button.dart';
import '../../../core/widgets/failure_snack.dart';
import '../../../core/widgets/form_row.dart';
import '../../../core/widgets/labeled_slider.dart';
import '../../../core/widgets/reji_select.dart';
import '../../../core/widgets/reji_switch.dart';
import '../repo/edit_provider.dart';

String _percent(double value) => '%${(value * 100).round()}';
String _seconds(double value) => '${value.toStringAsFixed(1)} sn';

/// Changes the selected clip.
class ClipDetails extends ConsumerWidget {
  const ClipDetails(this.projectId, {super.key});

  final int projectId;

  static const _usualBackground = 0xFF1B2A6B;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = editProvider(projectId);
    final clip = ref.watch(provider.select((s) => s.selected));
    final media = ref.watch(provider.select((s) => s.mediaOf(s.selected)));
    final isBilingual = ref.watch(provider.select((s) => s.isBilingual));
    final isSpeechRunning = ref.watch(
      provider.select((s) => s.isSpeechRunning),
    );
    final notifier = ref.read(provider.notifier);
    final muted = RejiText.body.copyWith(color: context.reji.textMuted);
    if (clip == null) {
      return Center(child: Text(EditStrings.nothingSelected, style: muted));
    }

    void change(TimelineClip changed) {
      notifier.remember();
      notifier.change(changed);
    }

    LabeledSlider volume(String label) => LabeledSlider(
      label: label,
      value: clip.volume,
      min: 0,
      max: 1,
      format: _percent,
      onStart: notifier.remember,
      onChanged: (value) => notifier.change(clip.copyWith(volume: value)),
    );

    final mediaSeconds = (media?.length?.inMilliseconds ?? 0) / 1000;
    final canSkip = mediaSeconds - clip.length;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Text(
          clip.title,
          style: RejiText.section,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: RejiSpace.xs),
        Text(
          '${clip.track.label}, ${timecode(clip.start)} - '
          '${timecode(clip.end)}',
          style: RejiText.caption.copyWith(color: context.reji.textMuted),
        ),
        const SizedBox(height: RejiSpace.lg),
        ...switch (clip.track) {
          TimelineTrack.video => [
            FormRow(
              label: EditStrings.framed,
              child: RejiSwitch(
                label: EditStrings.framed,
                value: clip.background != null,
                onChanged: (value) => change(
                  clip.copyWith(
                    background: () => value ? _usualBackground : null,
                  ),
                ),
              ),
            ),
            if (clip.background case final background?)
              FormRow(
                label: ShotStrings.background,
                child: ColorButton(
                  key: ValueKey(clip.id),
                  label: ShotStrings.background,
                  color: background,
                  onStart: notifier.remember,
                  onChanged: (color) =>
                      notifier.change(clip.copyWith(background: () => color)),
                ),
              ),
            FormRow(
              label: EditStrings.motion,
              child: RejiSelect(
                options: {
                  _usual: EditStrings.automatic,
                  for (final e in PictureEffect.values) e.name: e.label,
                },
                selected: clip.effect ?? _usual,
                onSelected: (effect) => change(clip.copyWith(effect: effect)),
              ),
            ),
            if (canSkip > 0.05)
              LabeledSlider(
                label: EditStrings.mediaStart,
                value: clip.mediaStart,
                min: 0,
                max: canSkip,
                format: _seconds,
                onStart: notifier.remember,
                onChanged: (value) =>
                    notifier.change(clip.copyWith(mediaStart: value)),
              ),
          ],
          TimelineTrack.text => [
            _TextBox(
              key: ValueKey(clip.id),
              text: clip.label,
              maxLength: 120,
              onStart: notifier.remember,
              onChanged: (text) {
                if (text.trim().isEmpty) return;
                notifier.change(clip.copyWith(label: text));
              },
            ),
            Text(EditStrings.accentNote, style: muted),
            FormRow(
              label: EditStrings.motion,
              child: RejiSelect(
                options: {
                  _usual: EditStrings.automatic,
                  for (final e in TextEffect.values) e.name: e.label,
                },
                selected: clip.effect ?? _usual,
                onSelected: (effect) => change(clip.copyWith(effect: effect)),
              ),
            ),
            if (isBilingual)
              FormRow(
                label: AppStrings.language,
                child: RejiSelect(
                  options: {for (final l in VideoLanguage.values) l: l.label},
                  selected: clip.language ?? VideoLanguage.both,
                  onSelected: (language) => change(
                    clip.copyWith(
                      language: () =>
                          language == VideoLanguage.both ? null : language,
                    ),
                  ),
                ),
              ),
          ],
          TimelineTrack.transition => [
            FormRow(
              label: clip.track.label,
              child: RejiSelect(
                options: {
                  for (final kind in TransitionKind.values)
                    kind.name: kind.label,
                },
                selected: clip.label,
                onSelected: (kind) => change(clip.copyWith(label: kind)),
              ),
            ),
            LabeledSlider(
              label: EditStrings.clipLength,
              value: clip.length,
              min: 0.3,
              max: 1.5,
              format: _seconds,
              onStart: notifier.remember,
              onChanged: (value) {
                final cut = (clip.start + clip.end) / 2;
                notifier.change(
                  clip.copyWith(start: cut - value / 2, end: cut + value / 2),
                );
              },
            ),
            volume(EditStrings.transitionSound),
          ],
          TimelineTrack.narration => [
            _Speech(
              key: ValueKey(clip.id),
              text: clip.label,
              isRunning: isSpeechRunning,
              onSpeak: notifier.speak,
            ),
            volume(EditStrings.volume),
            if (canSkip - clip.mediaStart > 0.1)
              Text(
                EditStrings.cutSpeech(canSkip - clip.mediaStart),
                style: muted.copyWith(color: context.reji.working),
              ),
            if (media?.kind == MediaKind.voice)
              Text(
                EditStrings.draftVoiceNote,
                style: muted.copyWith(color: context.reji.working),
              ),
            OutlinedButton(
              onPressed: () async {
                final isUsed = await notifier.useOwnVoice();
                if (!isUsed && context.mounted) {
                  showFailure(
                    context,
                    const ProjectFailure(EditStrings.notAdded),
                  );
                }
              },
              child: const Text(EditStrings.useOwnVoice),
            ),
          ],
          TimelineTrack.music => [volume(EditStrings.volume)],
        }.expand((row) => [row, const SizedBox(height: RejiSpace.md)]),
      ],
    );
  }

  static const _usual = '';
}

class _TextBox extends HookWidget {
  const _TextBox({
    super.key,
    required this.text,
    required this.maxLength,
    required this.onStart,
    required this.onChanged,
  });

  final String text;
  final int maxLength;
  final VoidCallback onStart;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: text);
    final isFocused = useRef(false);
    useEffect(() {
      // Undo and Claude change the text from outside.
      if (controller.text != text && !isFocused.value) controller.text = text;
      return null;
    }, [text]);

    return Focus(
      onFocusChange: (value) {
        isFocused.value = value;
        if (value) onStart();
        if (!value && controller.text.trim().isEmpty) controller.text = text;
      },
      child: TextField(
        controller: controller,
        minLines: 2,
        maxLines: 5,
        maxLength: maxLength,
        style: RejiText.body,
        decoration: const InputDecoration(counterText: ''),
        onChanged: onChanged,
      ),
    );
  }
}

class _Speech extends HookWidget {
  const _Speech({
    super.key,
    required this.text,
    required this.isRunning,
    required this.onSpeak,
  });

  final String text;
  final bool isRunning;
  final ValueChanged<String> onSpeak;

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: RejiSpace.sm,
      children: [
        TextField(
          controller: controller,
          minLines: 3,
          maxLines: 8,
          maxLength: 400,
          style: RejiText.body,
          decoration: const InputDecoration(counterText: ''),
        ),
        FilledButton(
          onPressed: isRunning ? null : () => onSpeak(controller.text),
          child: Text(
            isRunning ? EditStrings.speaking : EditStrings.speakAgain,
          ),
        ),
      ],
    );
  }
}
