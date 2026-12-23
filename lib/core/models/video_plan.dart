import 'dart:math';

import 'timeline.dart';

/// A stretch of the video with one picture, or a gap.
class VideoSegment {
  VideoSegment(this.clip, this.start, this.end);

  final TimelineClip? clip;
  final double start;
  final double end;

  /// Seconds that the picture starts before and stays after its own time,
  /// because of a transition.
  double lead = 0;
  double tail = 0;

  /// How the segment comes in.
  TransitionKind? transition;

  String get id => clip?.id ?? 'gap-$start';
  double get entry => start - lead;
  double get exit => end + tail;
}

typedef VideoFrame = ({
  VideoSegment current,

  /// Coming in over [current].
  VideoSegment? next,
  double progress,
});

/// What is on the screen at any moment. The preview and the export both follow
/// it, so they show the same video.
class VideoPlan {
  VideoPlan(Iterable<TimelineClip> clips)
    : _texts = _track(clips, TimelineTrack.text),
      duration = durationOf(clips) {
    var at = 0.0;
    for (final clip in _track(clips, TimelineTrack.video)) {
      if (clip.start > at + 0.001) {
        segments.add(VideoSegment(null, at, clip.start));
      }
      segments.add(VideoSegment(clip, clip.start, clip.end));
      at = clip.end;
    }
    if (duration > at + 0.001) segments.add(VideoSegment(null, at, duration));

    for (final transition in _track(clips, TimelineTrack.transition)) {
      for (var i = 0; i + 1 < segments.length; i++) {
        final (before, after) = (segments[i], segments[i + 1]);
        final cut = before.end;
        if (cut <= transition.start || cut >= transition.end) continue;
        final half = [
          cut - transition.start,
          transition.end - cut,
          (before.end - before.start) / 2,
          (after.end - after.start) / 2,
        ].reduce(min);
        before.tail = half;
        after
          ..lead = half
          ..transition =
              TransitionKind.values.asNameMap()[transition.label] ??
              TransitionKind.fade;
      }
    }
  }

  final segments = <VideoSegment>[];
  final double duration;
  final List<TimelineClip> _texts;

  static List<TimelineClip> _track(
    Iterable<TimelineClip> clips,
    TimelineTrack track,
  ) =>
      clips.where((clip) => clip.track == track).toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  /// Music alone does not make the video longer.
  static double durationOf(Iterable<TimelineClip> clips) {
    double end(Iterable<TimelineClip> clips) =>
        clips.fold(0, (end, clip) => max(end, clip.end));
    final length = end(clips.where((c) => c.track != TimelineTrack.music));
    return length == 0 ? end(clips) : length;
  }

  /// During a transition each segment keeps its own text.
  TimelineClip? textAt(VideoSegment segment, double position) {
    final at = position.clamp(segment.start, segment.end - 0.001);
    return _texts
        .where((text) => text.start <= at && at < text.end)
        .firstOrNull;
  }

  /// Seconds to the nearest text of the segment, 0 while one is shown.
  double textDistance(VideoSegment segment, double position) {
    final at = position.clamp(segment.start, segment.end);
    return _texts
        .where((text) => text.end > segment.start && text.start < segment.end)
        .fold(
          double.infinity,
          (nearest, text) =>
              min(nearest, max(0, max(text.start - at, at - text.end))),
        );
  }

  VideoFrame? frameAt(double position) {
    if (segments.isEmpty) return null;
    final index = segments.indexWhere((s) => position < s.end);
    final i = index < 0 ? segments.length - 1 : index;
    final segment = segments[i];
    if (segment.lead > 0 && position < segment.start + segment.lead) {
      return (
        current: segments[i - 1],
        next: segment,
        progress: (position - segment.entry) / (segment.lead * 2),
      );
    }
    if (segment.tail > 0 && position > segment.end - segment.tail) {
      return (
        current: segment,
        next: segments[i + 1],
        progress: (position - segment.end + segment.tail) / (segment.tail * 2),
      );
    }
    return (current: segment, next: null, progress: 0);
  }

  VideoSegment? after(VideoSegment segment) {
    final index = segments.indexOf(segment) + 1;
    return index < segments.length ? segments[index] : null;
  }
}
