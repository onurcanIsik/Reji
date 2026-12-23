import 'package:equatable/equatable.dart';

import '../constants/app_strings.dart';
import '../constants/model_strings.dart';
import '../utils/time_format.dart';
import 'video_brief.dart';

enum TimelineTrack {
  video(ModelStrings.trackVideo),
  text(ModelStrings.trackText),
  transition(ModelStrings.trackTransition),
  narration(AppStrings.narration),
  music(ModelStrings.trackMusic);

  const TimelineTrack(this.label);

  final String label;
}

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

  /// What the timeline shows.
  String get title => switch (track) {
    TimelineTrack.transition =>
      TransitionKind.values.asNameMap()[label]?.label ?? label,
    TimelineTrack.music => ModelStrings.music(label, volume),
    TimelineTrack.text => label.replaceAll('*', ''),
    _ => label,
  };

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

enum TransitionKind {
  fade(ModelStrings.fade),
  slide(ModelStrings.slide),
  push(ModelStrings.push),
  zoom(ModelStrings.zoomThrough),
  flip(ModelStrings.flip),
  circle(ModelStrings.circle);

  const TransitionKind(this.label);

  final String label;
}

/// How a recording moves while it plays.
enum PictureEffect {
  zoom(ModelStrings.slowZoom),
  tilt(ModelStrings.tilt),
  float(ModelStrings.float),
  rise(ModelStrings.riseIn),
  still(ModelStrings.still);

  const PictureEffect(this.label);

  final String label;
}

/// How a text appears.
enum TextEffect {
  rise(ModelStrings.wordByWord),
  pop(ModelStrings.pop),
  type(ModelStrings.typewriter),
  still(ModelStrings.still);

  const TextEffect(this.label);

  final String label;
}

enum MediaKind {
  recording(ModelStrings.recordedByClaude),
  image(ModelStrings.image),
  audio(ModelStrings.audio),

  /// Made with the natural voice, which may be published.
  speech(ModelStrings.speech),

  /// Made with the voices of macOS, which may not be published.
  voice(ModelStrings.draftVoice);

  const MediaKind(this.label);

  final String label;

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

  String get summary => switch (length) {
    final length? => '${kind.label}, ${shortTime(length)}',
    null => kind.label,
  };

  @override
  List<Object?> get props => [name, kind, color, length, path];
}
