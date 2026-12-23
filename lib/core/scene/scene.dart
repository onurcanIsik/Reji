import 'dart:math';
import 'dart:ui';

import 'package:flutter/animation.dart';
import 'package:vector_math/vector_math_64.dart' show Matrix4;

import '../models/timeline.dart';
import '../models/video_plan.dart';

/// Scenes are laid out for this width and scaled to the size of the output.
const sceneWidth = 360.0;

/// Width of the phone divided by its height.
const phoneAspect = 0.468;

/// One thing to draw. The preview turns layers into widgets and the export
/// draws them on a canvas, so both show the same picture.
sealed class SceneLayer {
  const SceneLayer(
    this.segment, {
    required this.matrix,
    required this.opacity,
    this.blur = Offset.zero,
    this.circle,
  });

  final VideoSegment segment;
  final Matrix4 matrix;
  final double opacity;
  final Offset blur;

  /// Radius of the visible circle in the middle, for the circle transition.
  final double? circle;
}

class BackdropLayer extends SceneLayer {
  const BackdropLayer(
    super.segment, {
    required super.matrix,
    required super.opacity,
    super.circle,
    required this.color,
    required this.time,
  });

  final int color;
  final double time;
}

class PictureLayer extends SceneLayer {
  const PictureLayer(
    super.segment, {
    required super.matrix,
    required super.opacity,
    super.blur,
    super.circle,
    required this.rect,
    required this.isFramed,
  });

  final Rect rect;

  /// Drawn as a phone. Otherwise the picture fills the screen.
  final bool isFramed;
}

class TextLayer extends SceneLayer {
  const TextLayer(
    super.segment, {
    required super.matrix,
    required super.opacity,
    super.blur,
    super.circle,
    required this.text,
    required this.age,
    required this.background,
  });

  final TimelineClip text;

  /// Seconds since the text began to appear.
  final double age;
  final int? background;
}

/// Everything on the screen at [position], from back to front.
List<SceneLayer> composeScene(VideoPlan plan, double position, double height) {
  final frame = plan.frameAt(position);
  if (frame == null) return const [];
  final scene = _Scene(plan, position, height);
  final (:current, :next, :progress) = frame;
  if (next == null) return scene.segment(current, const _Pose());

  final p = Curves.easeInOutCubic.transform(progress.clamp(0, 1));
  final (out, into) = _transition(
    next.transition ?? TransitionKind.fade,
    p,
    height,
    isFull: current.clip?.background == null || next.clip?.background == null,
  );
  final before = scene.segment(current, out);
  final after = scene.segment(next, into);
  if (into.circle != null) return [...before, ...after];

  final shared =
      plan.textAt(current, position)?.id == plan.textAt(next, position)?.id;
  return [
    ...before.whereType<BackdropLayer>(),
    ...after.whereType<BackdropLayer>(),
    ...before.whereType<PictureLayer>(),
    ...after.whereType<PictureLayer>(),
    if (shared)
      // The same text goes on over the cut.
      for (final layer in before.whereType<TextLayer>())
        TextLayer(
          layer.segment,
          matrix: Matrix4.identity(),
          opacity: 1,
          text: layer.text,
          age: layer.age,
          background: layer.background,
        )
    else ...[...before.whereType<TextLayer>(), ...after.whereType<TextLayer>()],
  ];
}

class _Pose {
  const _Pose({
    this.shift = Offset.zero,
    this.scale = 1,
    this.turn = 0,
    this.flip = 0,
    this.opacity = 1,
    this.backdrop = 1,
    this.blur = Offset.zero,
    this.circle,
  });

  final Offset shift;
  final double scale;

  /// Radians in the plane of the screen, and around the vertical axis.
  final double turn;
  final double flip;
  final double opacity;
  final double backdrop;
  final Offset blur;
  final double? circle;

  Matrix4 around(Offset center) {
    final matrix = Matrix4.translationValues(
      center.dx + shift.dx,
      center.dy + shift.dy,
      0,
    );
    if (flip != 0) {
      matrix.multiply(
        Matrix4.identity()
          ..setEntry(3, 2, 0.0011)
          ..rotateY(flip),
      );
    }
    return matrix
      ..rotateZ(turn)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }
}

(_Pose, _Pose) _transition(
  TransitionKind kind,
  double p,
  double height, {
  required bool isFull,
}) {
  final peak = sin(p * pi);
  // Two halves, for kinds that go out completely before they come in.
  final first = (p * 2).clamp(0.0, 1.0);
  final second = (p * 2 - 1).clamp(0.0, 1.0);
  final passing = (p / 0.65).clamp(0.0, 1.0);
  final arriving = (p / 0.65 - 0.35 / 0.65).clamp(0.0, 1.0);
  const width = sceneWidth * 1.08;
  return switch (kind) {
    TransitionKind.fade => (
      _Pose(scale: 1 - 0.04 * p, opacity: isFull ? 1 : 1 - second),
      _Pose(scale: 1.04 - 0.04 * p, opacity: p, backdrop: p),
    ),
    TransitionKind.slide => (
      _Pose(
        shift: Offset(-width * p, 0),
        turn: isFull ? 0 : -0.07 * p,
        blur: Offset(9 * peak, 0),
      ),
      _Pose(
        shift: Offset(width * (1 - p), 0),
        turn: isFull ? 0 : 0.07 * (1 - p),
        blur: Offset(9 * peak, 0),
        backdrop: p,
      ),
    ),
    TransitionKind.push => (
      _Pose(shift: Offset(0, -height * p), blur: Offset(0, 11 * peak)),
      _Pose(
        shift: Offset(0, height * (1 - p)),
        blur: Offset(0, 11 * peak),
        backdrop: p,
      ),
    ),
    TransitionKind.zoom => (
      _Pose(
        scale: 1 + 0.9 * passing,
        opacity: 1 - passing,
        blur: const Offset(8, 8) * passing,
      ),
      _Pose(
        scale: 0.62 + 0.38 * arriving,
        opacity: arriving,
        blur: const Offset(8, 8) * (1 - arriving),
        backdrop: p,
      ),
    ),
    TransitionKind.flip => (
      _Pose(flip: pi / 2 * first, opacity: first < 1 ? 1 : 0),
      _Pose(
        flip: -pi / 2 * (1 - second),
        opacity: second > 0 ? 1 : 0,
        backdrop: p,
      ),
    ),
    TransitionKind.circle => (
      _Pose(scale: 1 - 0.08 * p),
      _Pose(circle: p * sqrt(sceneWidth * sceneWidth + height * height) / 2),
    ),
  };
}

class _Scene {
  const _Scene(this.plan, this.position, this.height);

  final VideoPlan plan;
  final double position;
  final double height;

  static const _entrance = 0.7;
  static const _exit = 0.22;

  /// The first picture of the video is its cover, so it is not empty.
  static const _headStart = 0.38;

  /// For clips without an effect of their own.
  static const _automatic = [
    PictureEffect.tilt,
    PictureEffect.zoom,
    PictureEffect.float,
  ];

  /// How long the phone takes to make room for a text.
  static const _makeRoom = 0.55;

  Offset get _center => Offset(sceneWidth / 2, height / 2);

  List<SceneLayer> segment(VideoSegment segment, _Pose pose) {
    final clip = segment.clip;
    final background = clip?.background;
    final text = plan.textAt(segment, position);
    final isFramed = background != null;
    final rect = isFramed ? _phone(segment) : Offset.zero & _size;
    final (motion, visible) = clip == null
        ? (const _Pose(), 1.0)
        : _move(segment, clip, isFramed: isFramed);

    return [
      BackdropLayer(
        segment,
        matrix: Matrix4.identity(),
        opacity: pose.backdrop,
        circle: pose.circle,
        color: background ?? 0xFF000000,
        time: position,
      ),
      if (clip != null)
        PictureLayer(
          segment,
          matrix: pose.around(_center)..multiply(motion.around(rect.center)),
          opacity: pose.opacity * visible,
          blur: pose.blur,
          circle: pose.circle,
          rect: rect,
          isFramed: isFramed,
        ),
      if (text != null)
        TextLayer(
          segment,
          matrix: _Pose(shift: pose.shift, scale: pose.scale).around(_center),
          opacity:
              (pose.flip == 0
                  ? pose.opacity
                  : (1 - pose.flip.abs() / (pi / 2)) * pose.opacity) *
              _leaving(segment, text),
          blur: pose.blur,
          circle: pose.circle,
          text: text,
          age: position - _begin(segment, text),
          background: background,
        ),
    ];
  }

  Size get _size => Size(sceneWidth, height);

  /// The whole phone is always visible. It is larger while there is no text.
  Rect _phone(VideoSegment segment) {
    final away = plan.textDistance(segment, position);
    final room = Curves.easeInOutCubic.transform(
      (1 - away / _makeRoom).clamp(0, 1),
    );
    final top = lerpDouble(0.065, 0.262, room)! * height;
    final bottom = height * 0.952;
    final phone = bottom - top;
    return Rect.fromCenter(
      center: Offset(sceneWidth / 2, top + phone / 2),
      width: phone * phoneAspect,
      height: phone,
    );
  }

  (_Pose, double) _move(
    VideoSegment segment,
    TimelineClip clip, {
    required bool isFramed,
  }) {
    final effect =
        PictureEffect.values.asNameMap()[clip.effect] ??
        _automatic[plan.segments.indexOf(segment) % _automatic.length];
    final time = position - segment.entry;
    final t = (time / (segment.exit - segment.entry)).clamp(0.0, 1.0);
    if (!isFramed) {
      return (
        effect == PictureEffect.zoom
            ? _Pose(scale: 1 + 0.06 * t)
            : const _Pose(),
        1,
      );
    }

    final enters =
        effect == PictureEffect.rise ||
        effect != PictureEffect.still && segment.start == 0;
    final entry = enters
        ? Curves.easeOutCubic.transform(
            ((segment.start == 0 ? time + _headStart : time) / _entrance).clamp(
              0,
              1,
            ),
          )
        : 1.0;
    final drop = Offset(0, height * 0.42 * (1 - entry));
    final pose = switch (effect) {
      PictureEffect.zoom => _Pose(shift: drop, scale: 0.985 + 0.045 * t),
      PictureEffect.tilt => _Pose(
        shift: drop,
        scale: 0.97,
        flip: lerpDouble(-0.42, 0.26, Curves.easeInOut.transform(t))!,
        turn: lerpDouble(0.035, -0.02, t)!,
      ),
      PictureEffect.float => _Pose(
        shift: drop + Offset(0, 5 * sin(time * 1.7)),
        turn: 0.018 * sin(time * 1.1),
        scale: 0.98,
      ),
      PictureEffect.rise => _Pose(
        shift: drop,
        turn: 0.09 * (1 - entry),
        scale: 0.985 + 0.02 * t,
      ),
      PictureEffect.still => const _Pose(),
    };
    return (pose, (entry * 2).clamp(0, 1));
  }

  double _begin(VideoSegment segment, TimelineClip text) => text.start < 0.05
      ? text.start - _headStart
      : segment.lead > 0 && (text.start - segment.start).abs() < 0.05
      ? segment.start - segment.lead * 0.4
      : text.start;

  double _leaving(VideoSegment segment, TimelineClip text) {
    // The transition or the end of the video takes it away.
    if (text.end > segment.end - 0.05 &&
        (segment.tail > 0 || text.end >= plan.duration - 0.05)) {
      return 1;
    }
    // It goes on in the next segment.
    if (text.end > segment.end + 0.05) return 1;
    return ((text.end - position) / _exit).clamp(0, 1);
  }
}
