import 'dart:math';

import 'timeline.dart';
import 'video_brief.dart';

/// Changes by hand. All of them return the new timeline.
abstract final class TimelineEdits {
  static const minLength = 0.3;
  static const maxEnd = 180.0;

  static List<TimelineClip> _replace(
    List<TimelineClip> clips,
    TimelineClip changed,
  ) => [for (final clip in clips) clip.id == changed.id ? changed : clip];

  static List<TimelineClip> _videos(
    List<TimelineClip> clips,
    VideoLanguage language,
  ) =>
      clips
          .where((c) => c.track == TimelineTrack.video && c.isIn(language))
          .toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  /// Clips that follow the pictures. A video of one language only takes the
  /// clips of that language along.
  static bool _follows(TimelineClip clip, TimelineClip video) =>
      clip.track != TimelineTrack.music &&
      (video.language == null || video.language == clip.language);

  /// Room for [clip] between its neighbours.
  static ({double from, double to}) roomFor(
    List<TimelineClip> clips,
    TimelineClip clip,
  ) {
    final middle = (clip.start + clip.end) / 2;
    var (from, to) = (0.0, maxEnd);
    for (final other in clips) {
      if (other.id == clip.id || other.track != clip.track) continue;
      if (other.language != null &&
          clip.language != null &&
          other.language != clip.language) {
        continue;
      }
      if ((other.start + other.end) / 2 < middle) {
        from = max(from, other.end);
      } else {
        to = min(to, other.start);
      }
    }
    return (from: from, to: to);
  }

  /// Moves a clip that is not a video, up to its neighbours.
  static List<TimelineClip> move(
    List<TimelineClip> clips,
    TimelineClip clip,
    double start,
  ) {
    final room = roomFor(clips, clip);
    final last = max(room.from, room.to - clip.length);
    final at = start.clamp(room.from, last);
    return _replace(clips, clip.copyWith(start: at, end: at + clip.length));
  }

  /// Moves one edge of [clip]. Everything after a video moves along, so that
  /// no gap appears.
  static List<TimelineClip> trim(
    List<TimelineClip> clips,
    TimelineClip clip, {
    double? start,
    double? end,
    double? mediaSeconds,
  }) {
    final isVideo = clip.track == TimelineTrack.video;
    final hasMedia = isVideo || clip.track == TimelineTrack.narration;
    final longest = hasMedia && mediaSeconds != null
        ? mediaSeconds
        : maxEnd + clip.mediaStart;

    if (!isVideo) {
      final room = roomFor(clips, clip);
      if (start != null) {
        var from = room.from;
        if (hasMedia) from = max(from, clip.start - clip.mediaStart);
        final double at = start.clamp(from, max(from, clip.end - minLength));
        return _replace(
          clips,
          clip.copyWith(
            start: at,
            mediaStart: hasMedia ? clip.mediaStart + at - clip.start : null,
          ),
        );
      }
      final least = clip.start + minLength;
      final most = min(room.to, clip.start + longest - clip.mediaStart);
      return _replace(
        clips,
        clip.copyWith(end: end!.clamp(least, max(least, most))),
      );
    }

    final TimelineClip changed;
    if (start != null) {
      final skip = (start - clip.start).clamp(
        -clip.mediaStart,
        max(-clip.mediaStart, clip.length - minLength),
      );
      changed = clip.copyWith(
        mediaStart: clip.mediaStart + skip,
        end: clip.end - skip,
      );
    } else {
      final least = clip.start + minLength;
      final most = clip.start + longest - clip.mediaStart;
      changed = clip.copyWith(end: end!.clamp(least, max(least, most)));
    }
    final shift = changed.end - clip.end;
    final latest = clips
        .where((other) => _follows(other, clip))
        .fold(0.0, (latest, other) => max(latest, other.end));
    if (latest + shift > maxEnd) return clips;
    return [
      for (final other in clips)
        if (other.id == clip.id)
          changed
        else if (_follows(other, clip) &&
            _middleOrStart(other) >= clip.end - 0.01)
          other.copyWith(start: other.start + shift, end: other.end + shift)
        // What was over the part that is gone ends earlier.
        else if (shift < 0 &&
            _follows(other, clip) &&
            other.start >= clip.start &&
            other.end > changed.end)
          other.copyWith(
            start: min(other.start, changed.end - minLength),
            end: max(changed.end, other.start + minLength),
          )
        else
          other,
    ];
  }

  /// Transitions sit on a cut, so their middle counts.
  static double _middleOrStart(TimelineClip clip) =>
      clip.track == TimelineTrack.transition
      ? (clip.start + clip.end) / 2
      : clip.start;

  /// Puts a video at [index] and closes the gaps. Texts and voices go along
  /// with their picture, transitions stay on their cut.
  static List<TimelineClip> reorder(
    List<TimelineClip> clips,
    TimelineClip video,
    int index,
    VideoLanguage language,
  ) {
    final before = _videos(clips, language);
    final after = [...before]
      ..removeWhere((clip) => clip.id == video.id)
      ..insert(index.clamp(0, before.length - 1), video);
    final starts = <String, double>{};
    var at = 0.0;
    for (final clip in after) {
      starts[clip.id] = at;
      at += clip.length;
    }
    final cuts = [for (final clip in after.skip(1)) starts[clip.id]!];

    return [
      for (final clip in clips)
        if (starts[clip.id] case final start?)
          clip.copyWith(start: start, end: start + clip.length)
        else if (!_follows(clip, video))
          clip
        else if (clip.track == TimelineTrack.transition)
          _onCut(clip, before, cuts)
        else
          _along(clip, before, starts),
    ];
  }

  static TimelineClip _onCut(
    TimelineClip clip,
    List<TimelineClip> before,
    List<double> cuts,
  ) {
    final middle = (clip.start + clip.end) / 2;
    final index = before
        .skip(1)
        .toList()
        .indexWhere((video) => (video.start - middle).abs() < 0.06);
    if (index < 0) return clip;
    final half = clip.length / 2;
    return clip.copyWith(start: cuts[index] - half, end: cuts[index] + half);
  }

  static TimelineClip _along(
    TimelineClip clip,
    List<TimelineClip> before,
    Map<String, double> starts,
  ) {
    final picture = before
        .where((v) => v.start - 0.01 <= clip.start && clip.start < v.end)
        .firstOrNull;
    if (picture == null) return clip;
    final shift = starts[picture.id]! - picture.start;
    return clip.copyWith(start: clip.start + shift, end: clip.end + shift);
  }

  static List<({double start, double end})> gaps(
    List<TimelineClip> clips,
    VideoLanguage language,
  ) {
    final gaps = <({double start, double end})>[];
    var at = 0.0;
    for (final clip in _videos(clips, language)) {
      if (clip.start > at + 0.01) gaps.add((start: at, end: clip.start));
      at = max(at, clip.end);
    }
    return gaps;
  }

  /// Removes the stretches without a picture and what was in them.
  static List<TimelineClip> closeGaps(
    List<TimelineClip> clips,
    VideoLanguage language,
  ) {
    var result = clips;
    for (final gap in gaps(clips, language).reversed) {
      final length = gap.end - gap.start;
      final after = _videos(
        result,
        language,
      ).firstWhere((clip) => clip.start >= gap.end - 0.01);
      result = [
        for (final clip in result)
          if (!_follows(clip, after))
            clip
          else if (_middleOrStart(clip) >= gap.end - 0.01)
            clip.copyWith(start: clip.start - length, end: clip.end - length)
          else if (_middleOrStart(clip) < gap.start - 0.01)
            clip.end > gap.start && clip.track != TimelineTrack.transition
                ? clip.copyWith(
                    end: max(clip.start + minLength, min(clip.end, gap.start)),
                  )
                : clip,
      ];
    }
    return result;
  }

  /// The middle of every cut without a transition.
  static List<double> freeCuts(
    List<TimelineClip> clips,
    VideoLanguage language,
  ) {
    final videos = _videos(clips, language);
    final taken = [
      for (final clip in clips)
        if (clip.track == TimelineTrack.transition && clip.isIn(language))
          (clip.start + clip.end) / 2,
    ];
    return [
      for (var i = 1; i < videos.length; i++)
        if ((videos[i].start - videos[i - 1].end).abs() < 0.05 &&
            !taken.any((cut) => (cut - videos[i].start).abs() < 0.06))
          videos[i].start,
    ];
  }

  /// Where a dragged video goes when its middle is at [middle].
  static int indexAt(
    List<TimelineClip> clips,
    TimelineClip video,
    double middle,
    VideoLanguage language,
  ) => _videos(clips, language)
      .where((clip) => clip.id != video.id)
      .where((clip) => (clip.start + clip.end) / 2 < middle)
      .length;
}
