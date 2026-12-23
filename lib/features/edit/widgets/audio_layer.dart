import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/timeline.dart';
import '../../production/repo/production_provider.dart';
import '../../production/services/i_music_service.dart';
import '../repo/edit_provider.dart';
import 'clip_playback.dart';

/// Plays the narration and the music. It shows nothing.
class AudioLayer extends ConsumerWidget {
  const AudioLayer(this.projectId, {super.key});

  final int projectId;

  static const _preload = 1.0;

  /// How much of the music stays while someone speaks.
  static const _duck = 0.45;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = editProvider(projectId);
    final near = ref.watch(
      provider.select(
        (s) => [
          for (final clip in s.shownClips)
            if (clip.track == TimelineTrack.narration ||
                clip.track == TimelineTrack.music)
              if (s.position >= clip.start - _preload && s.position < clip.end)
                (clip, s.mediaOf(clip), s.position >= clip.start),
        ].asValue,
      ),
    );
    final sounds = ref.watch(transitionSoundsProvider).value ?? const {};
    final cuts = ref.watch(
      provider.select(
        (s) => [
          for (final segment in s.plan.segments)
            if (segment.transition case final kind?)
              if (s.position >=
                      segment.start - transitionSoundPeak - _preload &&
                  s.position < segment.start + 0.6)
                (
                  segment.start,
                  kind,
                  s.transitionVolume(segment.start),
                  s.position >= segment.start - transitionSoundPeak,
                ),
        ].asValue,
      ),
    );
    final isSpeaking = ref.watch(provider.select((s) => s.isSpeaking));

    return Stack(
      children: [
        for (final (cut, kind, volume, isActive) in cuts.items)
          if (sounds[kind] case final path?)
            ClipPlayback(
              projectId,
              key: ValueKey((cut, path)),
              clip: TimelineClip(
                id: 'cut-$cut',
                track: TimelineTrack.transition,
                label: kind.name,
                start: max(0, cut - transitionSoundPeak),
                end: cut + 0.6,
              ),
              path: path,
              isActive: isActive,
              isAudio: true,
              volume: volume * transitionSoundGain,
            ),
        for (final (clip, media, isActive) in near.items)
          if (media?.path case final path? when File(path).existsSync())
            ClipPlayback(
              projectId,
              key: ValueKey((clip.id, path)),
              clip: clip,
              path: path,
              isActive: isActive,
              isAudio: true,
              volume: clip.track == TimelineTrack.music && isSpeaking
                  ? clip.volume * _duck
                  : clip.volume,
              loopLength: clip.track == TimelineTrack.music
                  ? (media!.length?.inMilliseconds ?? 0) / 1000
                  : null,
            ),
      ],
    );
  }
}

/// Compares by content, so that the widget rebuilds only for real changes.
class _Items<T> {
  const _Items(this.items);

  final List<T> items;

  @override
  bool operator ==(Object other) =>
      other is _Items<T> &&
      other.items.length == items.length &&
      items.indexed.every((entry) => other.items[entry.$1] == entry.$2);

  @override
  int get hashCode => Object.hashAll(items);
}

extension<T> on List<T> {
  _Items<T> get asValue => _Items(this);
}
