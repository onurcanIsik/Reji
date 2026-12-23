import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/failure.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/timeline_edits.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/i_program_service.dart';
import '../../../core/services/storage_service.dart';
import '../../export/services/render_service.dart';
import '../../production/repo/production_provider.dart';
import '../services/i_media_service.dart';
import '../services/media_service.dart';
import 'edit_repo.dart';
import 'edit_state.dart';

final editRepoProvider = Provider(
  (ref) => EditRepo(
    ref.watch(storageServiceProvider),
    ref.watch(productionRepoProvider),
  ),
);

final mediaServiceProvider = Provider<IMediaService>(
  (ref) => MediaService(ref.watch(renderServiceProvider)),
);

final thumbnailProvider = FutureProvider.autoDispose.family<String?, MediaItem>(
  (ref, item) => ref.watch(mediaServiceProvider).thumbnail(item),
  retry: (_, _) => null,
);

/// Keyed by the project id.
final editProvider = NotifierProvider.autoDispose
    .family<EditNotifier, EditState, int>(EditNotifier.new);

class EditNotifier extends Notifier<EditState> {
  EditNotifier(this.projectId);

  final int projectId;

  static const _tick = Duration(milliseconds: 33);
  static const _travel = Duration(milliseconds: 520);
  static const _click = Duration(milliseconds: 160);
  static const _settle = Duration(milliseconds: 420);

  Timer? _timer;
  int _splits = 0;
  int _pending = 0;
  Future<void> _shows = Future.value();
  Future<void> _saves = Future.value();
  late EditRepo _repo;

  /// The timeline before changes that follow each other quickly, such as the
  /// steps of a drag. They are saved together.
  List<TimelineClip>? _unsaved;
  Timer? _saveTimer;
  static const _saveDelay = Duration(milliseconds: 350);

  @override
  EditState build() {
    _repo = ref.read(editRepoProvider);
    ref.onDispose(() {
      _timer?.cancel();
      _flush();
    });
    Future.microtask(load);
    return const EditState();
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    _flush();
    final clips = state.clips;
    await _saves;
    if (!ref.mounted) return;
    final result = await ref.read(editRepoProvider).getEdit(projectId);
    if (!ref.mounted) return;
    // Edited in the meantime.
    if (!identical(clips, state.clips)) return load();
    state = result.fold(
      (failure) => state.copyWith(failure: () => failure),
      (edit) => state.copyWith(
        media: edit.media,
        // Clips that Claude just saved appear when its cursor gets there.
        clips: _pending == 0 ? edit.clips : null,
        isBilingual: edit.language == VideoLanguage.both,
        language: state.isLoaded || edit.language == VideoLanguage.both
            ? null
            : edit.language,
        isLoaded: true,
      ),
    );
  }

  /// Plays a change that Claude already saved.
  Future<void> show(TimelineChange change) {
    _pending++;
    return _shows = _shows.then((_) async {
      try {
        if (ref.mounted) await _play(change);
      } finally {
        _pending--;
      }
      if (_pending == 0) await load();
    });
  }

  Future<void> _play(TimelineChange change) async {
    final TimelineChange(:before, :after) = change;
    final clip = after ?? before!;
    if (clip.language case final language?) setLanguage(language);

    if (before == null) {
      final start = TimeTarget(clip.track, clip.start);
      if (clip.track == TimelineTrack.video) {
        final action = L10n.current.editAddingClip;
        final source = MediaTarget(clip.label);
        await _point(EditCursor(target: source, action: action));
        await _point(
          EditCursor(
            target: source,
            action: action,
            isPressed: true,
            carried: clip.label,
          ),
          _click,
        );
        await _point(
          EditCursor(
            target: start,
            action: action,
            isPressed: true,
            carried: clip.label,
          ),
        );
      } else {
        final action = _describe(before, after);
        await _point(EditCursor(target: start, action: action));
        await _point(
          EditCursor(
            target: start,
            action: action,
            isPressed: true,
            draft: clip.copyWith(end: clip.start),
          ),
          _click,
        );
        await _point(
          EditCursor(
            target: TimeTarget(clip.track, clip.end),
            action: action,
            isPressed: true,
            draft: clip,
          ),
        );
      }
    } else {
      final action = _describe(before, after);
      final from = TimeTarget(before.track, _grip(before, after)(before));
      await _point(EditCursor(target: from, action: action, clipId: before.id));
      await _point(
        EditCursor(
          target: from,
          action: action,
          isPressed: true,
          clipId: before.id,
        ),
        _click,
      );
      if (after == null) {
        const delete = DeleteTarget();
        await _point(
          EditCursor(target: delete, action: action, clipId: before.id),
        );
        await _point(
          EditCursor(
            target: delete,
            action: action,
            isPressed: true,
            clipId: before.id,
          ),
          _click,
        );
      }
    }
    if (!ref.mounted) return;
    _apply(change);
    await _point(
      EditCursor(
        target: after == null
            ? const DeleteTarget()
            : TimeTarget(after.track, _grip(before, after)(after)),
        action: _describe(before, after),
        clipId: after?.id,
      ),
      _settle,
    );
    if (!ref.mounted) return;
    state = state.copyWith(cursor: EditCursor(target: state.cursor!.target));
  }

  Future<void> _point(EditCursor cursor, [Duration duration = _travel]) async {
    if (!ref.mounted) return;
    state = state.copyWith(cursor: cursor);
    await Future<void>.delayed(duration);
  }

  void _apply(TimelineChange change) {
    final TimelineChange(:before, :after) = change;
    final id = (before ?? after)!.id;
    final index = state.clips.indexWhere((clip) => clip.id == id);
    // The user deleted it in the meantime.
    if (before != null && index < 0) return;
    final clips = [...state.clips];
    if (after == null) {
      clips.removeAt(index);
    } else if (index < 0) {
      clips.add(after);
    } else {
      clips[index] = after;
    }
    state = state.copyWith(
      clips: clips,
      history: [...state.history, state.clips],
    );
    if (state.isPlaying) return;
    final clip = after ?? before!;
    final position = after == null
        ? clip.start
        : clip.start + min(0.5, clip.length / 2);
    state = state.copyWith(position: min(position, state.duration));
  }

  /// Where Claude holds the clip: at the edge that moves, or in the middle.
  double Function(TimelineClip) _grip(
    TimelineClip? before,
    TimelineClip? after,
  ) {
    if (after != null && (before == null || before.start == after.start)) {
      if (before?.end != after.end) return (clip) => clip.end;
    } else if (after != null && before!.end == after.end) {
      return (clip) => clip.start;
    }
    return (clip) => (clip.start + clip.end) / 2;
  }

  String _describe(TimelineClip? before, TimelineClip? after) {
    if (after == null) return L10n.current.editDeleting;
    if (before == null) {
      return switch (after.track) {
        TimelineTrack.video => L10n.current.editAddingClip,
        TimelineTrack.text => L10n.current.editAddingText,
        TimelineTrack.transition => L10n.current.editAddingTransition,
        TimelineTrack.narration => L10n.current.editAddingVoice,
        TimelineTrack.music => L10n.current.editAddingMusic,
      };
    }
    if (before.start == after.start && before.end == after.end) {
      return L10n.current.editChanging;
    }
    return (before.length - after.length).abs() < 0.001
        ? L10n.current.editMoving
        : L10n.current.editTrimming;
  }

  void togglePlay() {
    if (state.isPlaying) return _pause();
    if (state.duration == 0) return;
    final from = state.position >= state.duration ? 0.0 : state.position;
    state = state.copyWith(isPlaying: true, position: from);
    final watch = Stopwatch()..start();
    _timer = Timer.periodic(_tick, (_) {
      final position = from + watch.elapsedMicroseconds / 1e6;
      if (position >= state.duration) {
        state = state.copyWith(position: state.duration);
        _pause();
      } else {
        state = state.copyWith(position: position);
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    state = state.copyWith(isPlaying: false);
  }

  void seek(double seconds) {
    _pause();
    state = state.copyWith(position: seconds.clamp(0, state.duration));
  }

  void select(String? id) => state = state.copyWith(selectedId: () => id);

  void deleteSelected() {
    final id = state.selected?.id;
    if (id == null) return;
    _edit([
      for (final clip in state.clips)
        if (clip.id != id) clip,
    ]);
    select(null);
  }

  void splitSelected() {
    if (!state.canSplit) return;
    final id = state.selectedId;
    final at = state.position;
    final suffix = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    _edit([
      for (final clip in state.clips)
        if (clip.id == id) ...[
          clip.copyWith(end: at),
          clip.copyWith(
            id: '$suffix-${++_splits}',
            start: at,
            mediaStart: clip.mediaStart + at - clip.start,
          ),
        ] else
          clip,
    ]);
  }

  /// Copies files that the user picks into the project.
  Future<bool> importMedia([List<String>? dropped]) async {
    final service = ref.read(mediaServiceProvider);
    final paths = dropped ?? await service.pick();
    final names = {for (final item in state.media) item.name};
    var isComplete = true;
    for (final path in paths) {
      final item = await service.keep(projectId, path, names);
      if (item == null) {
        isComplete = false;
        continue;
      }
      names.add(item.name);
      await ref.read(productionRepoProvider).saveMedia(projectId, item);
    }
    await load();
    return isComplete;
  }

  /// Puts the media at the end of its track.
  void addToVideo(MediaItem item) {
    final isAudio = item.kind.isAudio;
    final track = isAudio ? TimelineTrack.music : TimelineTrack.video;
    final start = state.visibleClips
        .where((clip) => clip.track == track)
        .fold(0.0, (end, clip) => max(end, clip.end));
    final length = (item.length?.inMilliseconds ?? 3000) / 1000;
    final end = isAudio && state.duration > start
        ? min(start + length, state.duration)
        : start + length;
    if (end > EditRepo.maxSeconds) return;
    final clip = TimelineClip(
      id: DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      track: track,
      label: item.name,
      start: start,
      end: end,
      volume: isAudio ? 0.3 : 1,
    );
    _edit([...state.clips, clip]);
    select(clip.id);
  }

  /// Replaces the draft voice of the selected clip with a recording.
  Future<bool> useOwnVoice() async {
    final clip = state.selected;
    if (clip == null || clip.track != TimelineTrack.narration) return true;
    final service = ref.read(mediaServiceProvider);
    final path = (await service.pick()).firstOrNull;
    if (path == null) return true;
    final item = await service.keep(projectId, path, {
      for (final item in state.media) item.name,
    });
    if (item == null || item.kind != MediaKind.audio) return false;
    await ref.read(productionRepoProvider).saveMedia(projectId, item);
    await load();
    if (!ref.mounted) return true;
    final next = state.clips
        .where(
          (other) =>
              other.track == clip.track &&
              other.start >= clip.end - 0.001 &&
              (other.language == null ||
                  clip.language == null ||
                  other.language == clip.language),
        )
        .fold(EditRepo.maxSeconds, (start, other) => min(start, other.start));
    final end = clip.start + item.length!.inMilliseconds / 1000;
    _edit([
      for (final other in state.clips)
        other.id == clip.id
            ? clip.copyWith(
                media: item.name,
                mediaStart: 0,
                end: min(end, next),
              )
            : other,
    ]);
    return true;
  }

  void _flush() {
    _saveTimer?.cancel();
    final before = _unsaved;
    _unsaved = null;
    if (before != null) _write(before, _latest);
  }

  /// Everything until the next call is undone together.
  void remember() {
    _flush();
    if (state.history.lastOrNull == state.clips) return;
    state = state.copyWith(history: [...state.history, state.clips]);
  }

  /// Shows a change at once and saves it a moment later.
  void _changeLive(List<TimelineClip> clips) {
    _unsaved ??= state.clips;
    _latest = clips;
    state = state.copyWith(clips: clips);
    if (state.position > state.duration) {
      state = state.copyWith(position: state.duration);
    }
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDelay, _flush);
  }

  List<TimelineClip> _latest = const [];

  /// Changes the selected clip. Call [remember] first.
  void change(TimelineClip changed) => _changeLive([
    for (final clip in state.clips) clip.id == changed.id ? changed : clip,
  ]);

  /// The steps of a drag start from [from], the timeline before it.
  void moveClip(List<TimelineClip> from, TimelineClip clip, double start) =>
      _changeLive(TimelineEdits.move(from, clip, start));

  void trimClip(
    List<TimelineClip> from,
    TimelineClip clip, {
    double? start,
    double? end,
  }) => _changeLive(
    TimelineEdits.trim(
      from,
      clip,
      start: start,
      end: end,
      mediaSeconds: switch (state.mediaOf(clip)?.length) {
        final length? => length.inMilliseconds / 1000,
        null => null,
      },
    ),
  );

  void reorderVideo(TimelineClip clip, double middle) {
    final clips = state.clips;
    final index = TimelineEdits.indexAt(clips, clip, middle, state.language);
    final changed = TimelineEdits.reorder(clips, clip, index, state.language);
    if (!listEquals(changed, clips)) _edit(changed);
  }

  void closeGaps() =>
      _edit(TimelineEdits.closeGaps(state.clips, state.language));

  static String get _newId =>
      DateTime.now().microsecondsSinceEpoch.toRadixString(36);

  /// Adds a text at the playhead, or in the next free place.
  void addText(String text) {
    const length = 2.5;
    final start = _freeStart(TimelineTrack.text, state.position);
    final next = state.visibleClips
        .where((c) => c.track == TimelineTrack.text && c.start > start)
        .fold(TimelineEdits.maxEnd, (next, clip) => min(next, clip.start));
    final clip = TimelineClip(
      id: _newId,
      track: TimelineTrack.text,
      label: text,
      start: start,
      end: min(start + length, next),
      language: state.isBilingual ? state.language : null,
    );
    if (clip.length < TimelineEdits.minLength) return;
    _edit([...state.clips, clip]);
    select(clip.id);
  }

  double _freeStart(
    TimelineTrack track,
    double from, [
    double length = TimelineEdits.minLength,
  ]) {
    var start = from;
    final clips = state.visibleClips.where((c) => c.track == track).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    for (final clip in clips) {
      if (clip.end <= start) continue;
      if (clip.start >= start + length) break;
      start = clip.end;
    }
    return start;
  }

  /// Adds a transition on the cut that is nearest to the playhead.
  void addTransition() {
    final cuts = TimelineEdits.freeCuts(state.clips, state.language);
    if (cuts.isEmpty) return;
    double distance(double cut) => (cut - state.position).abs();
    final cut = cuts.reduce((a, b) => distance(b) < distance(a) ? b : a);
    final clip = TimelineClip(
      id: _newId,
      track: TimelineTrack.transition,
      label: TransitionKind.slide.name,
      start: cut - 0.3,
      end: cut + 0.3,
    );
    _edit([...state.clips, clip]);
    select(clip.id);
  }

  /// Reads [text] aloud at the playhead, or for the selected narration.
  Future<void> speak(String text) async {
    if (state.isSpeechRunning || text.trim().isEmpty) return;
    final old = state.selected?.track == TimelineTrack.narration
        ? state.selected
        : null;
    final language = old?.language ?? state.language;
    final position = state.position;
    state = state.copyWith(isSpeechRunning: true, failure: () => null);
    try {
      final item = await ref
          .read(narrationRepoProvider)
          .make(projectId, text.trim(), language);
      await ref.read(productionRepoProvider).saveMedia(projectId, item);
      await load();
      if (!ref.mounted) return;
      final length = item.length!.inMilliseconds / 1000;
      final start =
          old?.start ?? _freeStart(TimelineTrack.narration, position, length);
      final clip = TimelineClip(
        id: old?.id ?? _newId,
        track: TimelineTrack.narration,
        label: text.trim(),
        start: start,
        end: start + length,
        language: language,
        media: item.name,
        volume: old?.volume ?? 1,
      );
      final room = TimelineEdits.roomFor(state.clips, clip);
      _edit([
        for (final other in state.clips)
          if (other.id != clip.id) other,
        clip.copyWith(end: min(clip.end, room.to)),
      ]);
      select(clip.id);
    } on ProgramException catch (error) {
      _fail(error.message);
    } on FileSystemException {
      _fail(L10n.current.editNotAdded);
    } finally {
      if (ref.mounted) state = state.copyWith(isSpeechRunning: false);
    }
  }

  void _fail(String message) {
    if (!ref.mounted) return;
    state = state.copyWith(failure: () => ProjectFailure(message));
  }

  void undo() {
    _flush();
    if (state.history.isEmpty) return;
    final now = state.clips;
    state = state.copyWith(
      clips: state.history.last,
      history: state.history.sublist(0, state.history.length - 1),
    );
    _save(now);
  }

  void _edit(List<TimelineClip> clips) {
    _flush();
    final before = state.clips;
    state = state.copyWith(clips: clips, history: [...state.history, before]);
    _save(before);
  }

  void _save(List<TimelineClip> before) {
    final now = state.clips;
    if (state.position > state.duration) {
      state = state.copyWith(position: state.duration);
    }
    _write(before, now);
  }

  void _write(List<TimelineClip> before, List<TimelineClip> now) {
    final ids = {for (final clip in now) clip.id};
    _saves = _saves.then((_) async {
      final result = await _repo.save(
        projectId,
        put: now.where((clip) => !before.contains(clip)),
        remove: [
          for (final clip in before)
            if (!ids.contains(clip.id)) clip.id,
        ],
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        failure: () => result.fold((failure) => failure, (_) => null),
      );
    });
  }

  void setZoom(double value) => state = state.copyWith(zoom: value);

  void setSafeArea(bool value) => state = state.copyWith(showSafeArea: value);

  void setLanguage(VideoLanguage value) {
    if (value == state.language) return;
    state = state.copyWith(language: value);
    if (state.position > state.duration) seek(state.duration);
  }

  void toggleTrack(TimelineTrack track) {
    final tracks = {...state.disabledTracks};
    if (!tracks.remove(track)) tracks.add(track);
    state = state.copyWith(disabledTracks: tracks);
  }
}
