import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/timeline.dart';
import '../repo/edit_provider.dart';

enum _Grip { start, middle, end }

/// Moves a clip on the timeline, or trims it at its edges.
class DraggableClip extends HookWidget {
  const DraggableClip({
    super.key,
    required this.projectId,
    required this.clip,
    required this.scale,
    required this.child,
  });

  final int projectId;
  final TimelineClip clip;

  /// Pixels per second.
  final double scale;
  final Widget child;

  static const _edge = 8.0;
  static const _snap = 7.0;

  @override
  Widget build(BuildContext context) {
    final provider = editProvider(projectId);
    final notifier = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(provider.notifier);
    final origin =
        useRef<
          ({_Grip grip, double x, TimelineClip clip, List<TimelineClip> clips})?
        >(null);
    // A video changes its place when it is dropped.
    final carried = useState(0.0);
    final isVideo = clip.track == TimelineTrack.video;

    double snap(double seconds, List<TimelineClip> clips, double playhead) {
      final points = [
        0.0,
        playhead,
        for (final other in clips)
          if (other.id != clip.id && other.track == TimelineTrack.video) ...[
            other.start,
            other.end,
          ],
      ];
      return points
              .where((point) => (point - seconds).abs() * scale < _snap)
              .firstOrNull ??
          seconds;
    }

    void start(_Grip grip, DragStartDetails details) {
      final state = ProviderScope.containerOf(
        context,
        listen: false,
      ).read(provider);
      notifier
        ..select(clip.id)
        ..remember();
      origin.value = (
        grip: grip,
        x: details.globalPosition.dx,
        clip: clip,
        clips: state.clips,
      );
    }

    void update(DragUpdateDetails details) {
      final from = origin.value;
      if (from == null) return;
      final moved = details.globalPosition.dx - from.x;
      final playhead = ProviderScope.containerOf(
        context,
        listen: false,
      ).read(provider).position;
      double at(double seconds) =>
          snap(seconds + moved / scale, from.clips, playhead);
      switch (from.grip) {
        case _Grip.start:
          notifier.trimClip(from.clips, from.clip, start: at(from.clip.start));
        case _Grip.end:
          notifier.trimClip(from.clips, from.clip, end: at(from.clip.end));
        case _Grip.middle when isVideo:
          carried.value = moved;
        case _Grip.middle:
          final plain = from.clip.start + moved / scale;
          final byStart = at(from.clip.start);
          final byEnd = at(from.clip.end) - from.clip.length;
          notifier.moveClip(
            from.clips,
            from.clip,
            byStart != plain ? byStart : byEnd,
          );
      }
    }

    void end() {
      final from = origin.value;
      origin.value = null;
      final moved = carried.value;
      carried.value = 0;
      if (from == null || !isVideo || from.grip != _Grip.middle) return;
      if (moved.abs() < _snap) return;
      final middle = (from.clip.start + from.clip.end) / 2;
      notifier.reorderVideo(from.clip, middle + moved / scale);
    }

    Widget grip(_Grip grip, {double? left, double? right, double? width}) =>
        Positioned(
          left: left,
          right: right,
          width: width,
          top: 0,
          bottom: 0,
          child: MouseRegion(
            cursor: grip == _Grip.middle
                ? SystemMouseCursors.grab
                : SystemMouseCursors.resizeLeftRight,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              dragStartBehavior: DragStartBehavior.down,
              onTap: () => notifier.select(clip.id),
              onHorizontalDragStart: (details) => start(grip, details),
              onHorizontalDragUpdate: update,
              onHorizontalDragEnd: (_) => end(),
              onHorizontalDragCancel: end,
            ),
          ),
        );

    // A transition stays on its cut.
    if (clip.track == TimelineTrack.transition) return child;
    final edge = min(_edge, clip.length * scale / 4);
    return Transform.translate(
      offset: Offset(carried.value, 0),
      child: Opacity(
        opacity: carried.value == 0 ? 1 : 0.7,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            child,
            grip(_Grip.middle, left: edge, right: edge),
            grip(_Grip.start, left: 0, width: edge),
            grip(_Grip.end, right: 0, width: edge),
          ],
        ),
      ),
    );
  }
}
