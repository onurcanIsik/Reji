import 'dart:math';

import 'package:equatable/equatable.dart';

import '../../../core/failure.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/models/video_plan.dart';

/// What Claude's cursor points at.
sealed class CursorTarget extends Equatable {
  const CursorTarget();
}

class MediaTarget extends CursorTarget {
  const MediaTarget(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

class TimeTarget extends CursorTarget {
  const TimeTarget(this.track, this.seconds);

  final TimelineTrack track;
  final double seconds;

  @override
  List<Object?> get props => [track, seconds];
}

class DeleteTarget extends CursorTarget {
  const DeleteTarget();

  @override
  List<Object?> get props => const [];
}

class EditCursor extends Equatable {
  const EditCursor({
    required this.target,
    this.action,
    this.isPressed = false,
    this.carried,
    this.draft,
    this.clipId,
  });

  final CursorTarget target;

  /// Null while Claude is not touching anything.
  final String? action;
  final bool isPressed;

  /// Name of the media being dragged.
  final String? carried;

  /// The clip being drawn, not on the timeline yet.
  final TimelineClip? draft;

  /// The clip being worked on.
  final String? clipId;

  @override
  List<Object?> get props => [
    target,
    action,
    isPressed,
    carried,
    draft,
    clipId,
  ];
}

class EditState extends Equatable {
  const EditState({
    this.media = const [],
    this.clips = const [],
    this.isBilingual = false,
    this.isLoaded = false,
    this.history = const [],
    this.selectedId,
    this.position = 0,
    this.isPlaying = false,
    this.zoom = 0.2,
    this.showSafeArea = true,
    this.disabledTracks = const {},
    this.language = VideoLanguage.tr,
    this.cursor,
    this.isSpeechRunning = false,
    this.failure,
  });

  static const _minSpan = 10.0;

  final List<MediaItem> media;

  /// Clips of every language.
  final List<TimelineClip> clips;
  final bool isBilingual;
  final bool isLoaded;
  final List<List<TimelineClip>> history;
  final String? selectedId;
  final double position;
  final bool isPlaying;

  /// Slider value from 0 to 1. At 0.2 the video fits the window.
  final double zoom;
  final bool showSafeArea;
  final Set<TimelineTrack> disabledTracks;
  final VideoLanguage language;
  final EditCursor? cursor;

  /// Whether a text is being read aloud into a file.
  final bool isSpeechRunning;
  final Failure? failure;

  Iterable<TimelineClip> get visibleClips =>
      clips.where((clip) => clip.isIn(language));

  double get duration => VideoPlan.durationOf(visibleClips);

  /// Without the tracks that are turned off.
  List<TimelineClip> get shownClips => [
    for (final clip in visibleClips)
      if (!disabledTracks.contains(clip.track)) clip,
  ];

  VideoPlan get plan => VideoPlan(shownClips);

  bool get isSpeaking => clipAt(TimelineTrack.narration) != null;

  /// How loud the transition over a cut is.
  double transitionVolume(double cut) =>
      visibleClips
          .where(
            (clip) =>
                clip.track == TimelineTrack.transition &&
                clip.start < cut &&
                clip.end > cut,
          )
          .firstOrNull
          ?.volume ??
      1;

  /// Seconds that the timeline shows.
  double get span => visibleClips.fold(
    max(_minSpan, duration),
    (end, clip) => max(end, clip.end),
  );

  double get zoomFactor => pow(4, zoom - 0.2).toDouble();

  TimelineClip? get selected =>
      visibleClips.where((clip) => clip.id == selectedId).firstOrNull;

  bool get canSplit {
    final clip = selected;
    return clip != null && position > clip.start && position < clip.end;
  }

  /// The clip under the playhead.
  TimelineClip? clipAt(TimelineTrack track) {
    if (disabledTracks.contains(track)) return null;
    return visibleClips
        .where(
          (clip) =>
              clip.track == track &&
              clip.start <= position &&
              position < clip.end,
        )
        .firstOrNull;
  }

  MediaItem? mediaOf(TimelineClip? clip) => clip == null
      ? null
      : media.where((item) => item.name == clip.mediaName).firstOrNull;

  EditState copyWith({
    List<MediaItem>? media,
    List<TimelineClip>? clips,
    bool? isBilingual,
    bool? isLoaded,
    List<List<TimelineClip>>? history,
    String? Function()? selectedId,
    double? position,
    bool? isPlaying,
    double? zoom,
    bool? showSafeArea,
    Set<TimelineTrack>? disabledTracks,
    VideoLanguage? language,
    EditCursor? cursor,
    bool? isSpeechRunning,
    Failure? Function()? failure,
  }) => EditState(
    media: media ?? this.media,
    clips: clips ?? this.clips,
    isBilingual: isBilingual ?? this.isBilingual,
    isLoaded: isLoaded ?? this.isLoaded,
    history: history ?? this.history,
    selectedId: selectedId != null ? selectedId() : this.selectedId,
    position: position ?? this.position,
    isPlaying: isPlaying ?? this.isPlaying,
    zoom: zoom ?? this.zoom,
    showSafeArea: showSafeArea ?? this.showSafeArea,
    disabledTracks: disabledTracks ?? this.disabledTracks,
    language: language ?? this.language,
    cursor: cursor ?? this.cursor,
    isSpeechRunning: isSpeechRunning ?? this.isSpeechRunning,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    media,
    clips,
    isBilingual,
    isLoaded,
    history,
    selectedId,
    position,
    isPlaying,
    zoom,
    showSafeArea,
    disabledTracks,
    language,
    cursor,
    isSpeechRunning,
    failure,
  ];
}
