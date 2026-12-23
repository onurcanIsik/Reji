import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../core/models/timeline.dart';
import '../repo/edit_provider.dart';

/// Plays the part of a recording or a sound that is under the playhead.
class ClipPlayback extends ConsumerStatefulWidget {
  const ClipPlayback(
    this.projectId, {
    super.key,
    required this.clip,
    required this.path,
    this.entry,
    this.isActive = true,
    this.isAudio = false,
    this.volume = 0,
    this.loopLength,
  });

  final int projectId;
  final TimelineClip clip;
  final String path;

  /// When it appears, for clips that start early because of a transition.
  final double? entry;

  /// An inactive player waits at its first picture, so that it starts without
  /// a delay.
  final bool isActive;
  final bool isAudio;
  final double volume;

  /// Starts over after this many seconds.
  final double? loopLength;

  @override
  ConsumerState<ClipPlayback> createState() => _ClipPlaybackState();
}

class _ClipPlaybackState extends ConsumerState<ClipPlayback> {
  final _player = Player();
  late final _controller = widget.isAudio ? null : VideoController(_player);
  Future<void> _work = Future.value();

  @override
  void initState() {
    super.initState();
    if (widget.loopLength != null) {
      _run(() => _player.setPlaylistMode(PlaylistMode.single));
    }
    _setVolume();
    _open();
  }

  @override
  void didUpdateWidget(ClipPlayback old) {
    super.didUpdateWidget(old);
    if (old.volume != widget.volume) _setVolume();
    if (old.path != widget.path) {
      _open();
    } else if (old.clip != widget.clip || old.isActive != widget.isActive) {
      _sync();
    }
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }

  void _run(Future<void> Function() action) => _work = _work.then((_) async {
    if (mounted) await action();
  });

  /// The player's volume is cubic, the one of FFmpeg is linear.
  void _setVolume() =>
      _run(() => _player.setVolume(100 * pow(widget.volume, 1 / 3).toDouble()));

  bool get _isPlaying =>
      widget.isActive && ref.read(editProvider(widget.projectId)).isPlaying;

  Duration get _offset {
    final entry = widget.entry ?? widget.clip.start;
    final position = widget.isActive
        ? max(entry, ref.read(editProvider(widget.projectId)).position)
        : entry;
    var seconds = max(
      0.0,
      widget.clip.mediaStart + position - widget.clip.start,
    );
    if (widget.loopLength case final length? when length > 0) {
      seconds %= length;
    }
    return Duration(milliseconds: (seconds * 1000).round());
  }

  void _open() => _run(() async {
    await _player.open(Media(Uri.file(widget.path).toString()), play: false);
    // Seeking before the file is loaded has no effect.
    if (_player.state.duration == Duration.zero) {
      await _player.stream.duration
          .firstWhere(
            (length) => length > Duration.zero,
            orElse: () => Duration.zero,
          )
          .timeout(const Duration(seconds: 5), onTimeout: () => Duration.zero);
    }
    if (mounted) await _seek();
  });

  void _sync() => _run(_seek);

  Future<void> _seek() async {
    await _player.seek(_offset);
    if (!mounted) return;
    await (_isPlaying ? _player.play() : _player.pause());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      editProvider(widget.projectId)
          .select((s) => (s.isPlaying, s.isPlaying ? null : s.position)),
      (_, _) => _sync(),
    );
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();
    return Video(
      controller: controller,
      controls: NoVideoControls,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
    );
  }
}
