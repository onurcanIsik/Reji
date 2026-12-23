import 'package:equatable/equatable.dart';

import 'video_brief.dart';

enum TimelineTrack { video, text, transition, narration, music }

/// Times are in seconds.
class TimelineClip extends Equatable {
  const TimelineClip({
    required this.id,
    required this.track,
    required this.label,
    required this.start,
    required this.end,
    this.mediaStart = 0,
    this.background,
    this.language,
    this.media,
    this.volume = 1,
    this.effect,
  });

  final String id;
  final TimelineTrack track;

  /// The text to show or to say, the name of the media, or the kind of the
  /// transition.
  final String label;
  final double start;
  final double end;

  /// Where the clip starts inside its media.
  final double mediaStart;

  /// ARGB. With a background the video sits in a frame below the text,
  /// without one it fills the screen.
  final int? background;

  /// Null when the clip belongs to every language.
  final VideoLanguage? language;

  /// Name of the media when [label] is something else.
  final String? media;

  /// From 0 to 1.
  final double volume;

  /// Name of a [PictureEffect] or a [TextEffect]. Null for the usual one.
  final String? effect;

  String get mediaName => media ?? label;

  double get length => end - start;

  bool isIn(VideoLanguage value) => language == null || language == value;

  bool overlaps(TimelineClip other) =>
      track == other.track &&
      (language == null ||
          other.language == null ||
          language == other.language) &&
      start < other.end - 0.001 &&
      other.start < end - 0.001;

  TimelineClip copyWith({
    String? id,
    String? label,
    double? start,
    double? end,
    double? mediaStart,
    int? Function()? background,
    VideoLanguage? Function()? language,
    double? volume,
    String? media,
    String? effect,
  }) => TimelineClip(
    id: id ?? this.id,
    track: track,
    label: label ?? this.label,
    start: start ?? this.start,
    end: end ?? this.end,
    mediaStart: mediaStart ?? this.mediaStart,
    background: background != null ? background() : this.background,
    language: language != null ? language() : this.language,
    media: media ?? this.media,
    volume: volume ?? this.volume,
    effect: effect ?? this.effect,
  );

  @override
  List<Object?> get props => [
    id,
    track,
    label,
    start,
    end,
    mediaStart,
    background,
    language,
    media,
    volume,
    effect,
  ];
}

/// A clip that was added, changed or removed.
class TimelineChange extends Equatable {
  const TimelineChange({this.before, this.after})
    : assert(before != null || after != null);

  final TimelineClip? before;
  final TimelineClip? after;

  @override
  List<Object?> get props => [before, after];
}

enum TransitionKind { fade, slide, push, zoom, flip, circle }

/// How a recording moves while it plays.
enum PictureEffect { zoom, tilt, float, rise, still }

/// How a text appears.
enum TextEffect { rise, pop, type, still }

enum MediaKind {
  recording,
  image,
  audio,

  /// Made with the natural voice, which may be published.
  speech,

  /// Made with the voices of macOS, which may not be published.
  voice;

  bool get isAudio => this == audio || this == speech || this == voice;
}

class MediaItem extends Equatable {
  const MediaItem({
    required this.name,
    required this.kind,
    this.color = 0xFF3A4046,
    this.length,
    this.path,
  });

  final String name;
  final MediaKind kind;

  /// ARGB thumbnail color.
  final int color;
  final Duration? length;

  /// Null for sample media.
  final String? path;

  @override
  List<Object?> get props => [name, kind, color, length, path];
}
