import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/labels.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/timeline_edits.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/reji_dialog.dart';
import '../repo/edit_provider.dart';
import '../repo/edit_state.dart';
import '../view/speech_dialog.dart';
import 'draggable_clip.dart';
import 'timeline_clip_view.dart';
import 'timeline_painters.dart';

double _trackHeight(TimelineTrack track) => switch (track) {
  TimelineTrack.video => RejiSize.trackVideo,
  TimelineTrack.music => RejiSize.trackMusic,
  _ => RejiSize.track,
};

class TimelinePanel extends StatelessWidget {
  const TimelinePanel(this.projectId, {super.key, required this.spotKey});

  final int projectId;

  /// Marks what Claude's cursor points at.
  final Key spotKey;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.panel,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Toolbar(projectId, spotKey: spotKey),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TrackHeaders(projectId),
              Expanded(child: _Tracks(projectId, spotKey: spotKey)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar(this.projectId, {required this.spotKey});

  final int projectId;
  final Key spotKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = editProvider(projectId);
    final c = context.reji;
    final notifier = ref.read(provider.notifier);
    final canSplit = ref.watch(provider.select((s) => s.canSplit));
    final hasSelection = ref.watch(provider.select((s) => s.selected != null));
    final zoom = ref.watch(provider.select((s) => s.zoom));
    final hasGaps = ref.watch(
      provider.select(
        (s) => TimelineEdits.gaps(s.clips, s.language).isNotEmpty,
      ),
    );
    final hasFreeCut = ref.watch(
      provider.select(
        (s) => TimelineEdits.freeCuts(s.clips, s.language).isNotEmpty,
      ),
    );
    final isSpeechRunning = ref.watch(
      provider.select((s) => s.isSpeechRunning),
    );
    final isPointed = ref.watch(
      provider.select((s) => s.cursor?.target is DeleteTarget),
    );

    return Container(
      height: 41,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.editSplit,
            onPressed: canSplit ? notifier.splitSelected : null,
            icon: const SplitIcon(),
          ),
          IconButton(
            key: isPointed ? spotKey : null,
            tooltip: l10n.delete,
            onPressed: hasSelection ? notifier.deleteSelected : null,
            icon: const Icon(Icons.delete_outline),
          ),
          IconButton(
            tooltip: l10n.editCloseGaps,
            onPressed: hasGaps ? notifier.closeGaps : null,
            icon: const Icon(Icons.compress),
          ),
          const SizedBox(width: RejiSpace.sm),
          _AddButton(
            label: l10n.editAddText,
            onPressed: () => notifier.addText(l10n.editNewText),
          ),
          _AddButton(
            label: l10n.editAddTransition,
            onPressed: hasFreeCut ? notifier.addTransition : null,
          ),
          _AddButton(
            label: isSpeechRunning ? l10n.editSpeaking : l10n.editAddSpeech,
            onPressed: isSpeechRunning
                ? null
                : () async {
                    notifier.select(null);
                    final text = await showRejiDialog<String>(
                      context,
                      const SpeechDialog(),
                    );
                    if (text != null) await notifier.speak(text);
                  },
          ),
          const Spacer(),
          Text(l10n.editZoom, style: RejiText.body.copyWith(color: c.textSoft)),
          SizedBox(
            width: 130,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 6,
                activeTrackColor: c.textMuted,
                inactiveTrackColor: c.lineControl,
                thumbColor: c.textMuted,
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 7,
                  elevation: 0,
                  pressedElevation: 0,
                ),
              ),
              child: Slider(
                value: zoom,
                onChanged: notifier.setZoom,
                semanticFormatterCallback: (value) =>
                    '${l10n.editZoom} ${l10n.percent((value * 100).round())}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(
      foregroundColor: context.reji.textSoft,
      textStyle: RejiText.caption,
      minimumSize: const Size(0, RejiSize.controlCompact),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RejiRadius.control),
      ),
    ),
    onPressed: onPressed,
    icon: const Icon(Icons.add, size: 14),
    label: Text(label),
  );
}

class _TrackHeaders extends ConsumerWidget {
  const _TrackHeaders(this.projectId);

  final int projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = editProvider(projectId);
    final c = context.reji;
    final disabled = ref.watch(provider.select((s) => s.disabledTracks));
    final notifier = ref.read(provider.notifier);

    return Container(
      width: RejiSize.trackHeader,
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: c.line)),
      ),
      child: Column(
        children: [
          _Lane(height: RejiSize.ruler, color: c.line),
          for (final track in TimelineTrack.values)
            _Lane(
              height: _trackHeight(track),
              child: Padding(
                padding: const EdgeInsets.only(left: 14, right: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(track.label(l10n), style: RejiText.body),
                    ),
                    if (track != TimelineTrack.transition)
                      IconButton(
                        tooltip: disabled.contains(track)
                            ? l10n.editShowTrack(track.label(l10n))
                            : l10n.editHideTrack(track.label(l10n)),
                        onPressed: () => notifier.toggleTrack(track),
                        icon: Icon(
                          _icon(track, disabled.contains(track)),
                          size: 15,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  IconData _icon(TimelineTrack track, bool disabled) => switch (track) {
    TimelineTrack.narration || TimelineTrack.music =>
      disabled ? Icons.volume_off_outlined : Icons.volume_down_outlined,
    _ => disabled ? Icons.visibility_off_outlined : Icons.visibility_outlined,
  };
}

class _Lane extends StatelessWidget {
  const _Lane({required this.height, this.color, this.child});

  final double height;
  final Color? color;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Container(
    height: height + 1,
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: color ?? context.reji.lineSoft)),
    ),
    child: child,
  );
}

class _Tracks extends ConsumerWidget {
  const _Tracks(this.projectId, {required this.spotKey});

  final int projectId;
  final Key spotKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = editProvider(projectId);
    final c = context.reji;
    final clips = ref.watch(provider.select((s) => s.clips));
    final selectedId = ref.watch(provider.select((s) => s.selectedId));
    final disabled = ref.watch(provider.select((s) => s.disabledTracks));
    final zoom = ref.watch(provider.select((s) => s.zoomFactor));
    final duration = ref.watch(provider.select((s) => s.span));
    final language = ref.watch(provider.select((s) => s.language));
    final cursor = ref.watch(provider.select((s) => s.cursor));
    final notifier = ref.read(provider.notifier);
    final motion = cursor?.action == null
        ? Duration.zero
        : const Duration(milliseconds: 380);

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = (constraints.maxWidth - 18) / duration * zoom;
        final width = max(constraints.maxWidth, duration * scale + 18);
        void seek(Offset position) => notifier.seek(position.dx / scale);

        Widget place(TimelineClip clip, Widget child) => AnimatedPositioned(
          key: ValueKey(clip.id),
          duration: motion,
          curve: Curves.easeInOutCubic,
          left: clip.start * scale + 1,
          width: max(2, clip.length * scale - 2),
          top: 4,
          bottom: 4,
          child: child,
        );

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Stack(
              children: [
                Column(
                  children: [
                    GestureDetector(
                      key: const ValueKey('ruler'),
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) => seek(details.localPosition),
                      onHorizontalDragUpdate: (details) =>
                          seek(details.localPosition),
                      child: _Lane(
                        height: RejiSize.ruler,
                        color: c.line,
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: RulerPainter(
                            scale: scale,
                            duration: duration,
                            lineColor: c.lineField,
                            textColor: c.textMuted,
                          ),
                        ),
                      ),
                    ),
                    for (final track in TimelineTrack.values)
                      _Lane(
                        height: _trackHeight(track),
                        child: Opacity(
                          opacity: disabled.contains(track) ? 0.35 : 1,
                          child: Stack(
                            children: [
                              for (final clip in clips)
                                if (clip.track == track && clip.isIn(language))
                                  place(
                                    clip,
                                    DraggableClip(
                                      projectId: projectId,
                                      clip: clip,
                                      scale: scale,
                                      child: TimelineClipView(
                                        clip: clip,
                                        selected: clip.id == selectedId,
                                        isHeld: clip.id == cursor?.clipId,
                                        onTap: () => notifier.select(clip.id),
                                      ),
                                    ),
                                  ),
                              if (cursor?.draft case final draft?
                                  when draft.track == track &&
                                      !clips.any((clip) => clip.id == draft.id))
                                place(
                                  draft,
                                  Opacity(
                                    opacity: 0.6,
                                    child: TimelineClipView(
                                      clip: draft,
                                      selected: false,
                                    ),
                                  ),
                                ),
                              if (cursor?.target
                                  case TimeTarget(
                                    :final seconds,
                                    track: final t,
                                  )
                                  when t == track)
                                Positioned(
                                  key: spotKey,
                                  left: seconds * scale,
                                  width: 0,
                                  top: 0,
                                  bottom: 0,
                                  child: const SizedBox(),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: _Playhead(projectId, scale: scale),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Playhead extends ConsumerWidget {
  const _Playhead(this.projectId, {required this.scale});

  final int projectId;
  final double scale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = editProvider(projectId);
    final position = ref.watch(provider.select((s) => s.position));
    return CustomPaint(
      painter: PlayheadPainter(x: position * scale, color: context.reji.onClip),
    );
  }
}
