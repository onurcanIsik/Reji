import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/models/timeline.dart';
import '../../../core/scene/scene.dart';
import '../../../core/scene/scene_painters.dart';
import '../../../core/theme/reji_theme.dart';
import '../repo/edit_provider.dart';
import '../repo/edit_state.dart';
import 'clip_playback.dart';

/// The frame under the playhead.
class VideoPreview extends ConsumerWidget {
  const VideoPreview(this.projectId, {super.key, this.showGuides = true});

  final int projectId;
  final bool showGuides;

  static const _height = sceneWidth * 16 / 9;
  static const _preload = 1.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(editProvider(projectId));
    final plan = state.plan;
    final layers = composeScene(plan, state.position, _height);
    final frame = plan.frameAt(state.position);
    // The following picture is loaded a moment before it is needed.
    final waiting = frame == null || frame.next != null
        ? null
        : plan.after(frame.current);
    final isNear = waiting != null && state.position > waiting.entry - _preload;

    return FittedBox(
      child: SizedBox(
        width: sceneWidth,
        height: _height,
        child: ClipRect(
          child: ColoredBox(
            color: Colors.black,
            child: Stack(
              children: [
                if (isNear)
                  for (final layer in composeScene(
                    plan,
                    waiting.start + waiting.lead + 0.001,
                    _height,
                  ).whereType<PictureLayer>())
                    _layer(context, state, layer, isActive: false),
                for (final layer in layers)
                  if (layer.opacity > 0)
                    _layer(context, state, layer, isActive: true),
                if (state.isLoaded && state.clips.isEmpty)
                  Center(
                    child: Text(
                      l10n.editEmpty,
                      textScaler: TextScaler.noScaling,
                      style: RejiText.body.copyWith(
                        color: context.reji.textMuted,
                      ),
                    ),
                  ),
                if (showGuides && state.showSafeArea)
                  const Positioned(
                    left: 18,
                    right: 18,
                    top: 44,
                    bottom: 104,
                    child: CustomPaint(painter: _DashedBorderPainter()),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _layer(
    BuildContext context,
    EditState state,
    SceneLayer layer, {
    required bool isActive,
  }) {
    Widget child = switch (layer) {
      BackdropLayer(:final color, :final time) => CustomPaint(
        painter: _ScenePainter(
          (canvas, area) => paintBackdrop(canvas, area, color, time),
        ),
      ),
      PictureLayer() => _PhoneView(
        projectId,
        layer: layer,
        media: state.mediaOf(layer.segment.clip),
        isActive: isActive,
      ),
      TextLayer() => CustomPaint(
        painter: _ScenePainter(
          (canvas, area) => paintSceneText(canvas, layer, area.height),
        ),
      ),
    };
    child = Transform(transform: layer.matrix, child: child);
    // The widgets around a player stay the same, so that it is not rebuilt.
    child = Opacity(opacity: isActive ? layer.opacity : 0, child: child);
    child = ImageFiltered(
      enabled: layer.blur != Offset.zero,
      imageFilter: ui.ImageFilter.blur(
        sigmaX: layer.blur.dx,
        sigmaY: layer.blur.dy,
        tileMode: TileMode.decal,
      ),
      child: child,
    );
    return Positioned.fill(
      key: ValueKey((layer.runtimeType, layer.segment.id)),
      child: ClipPath(
        clipper: _CircleClipper(layer.circle),
        clipBehavior: layer.circle == null ? Clip.none : Clip.antiAlias,
        child: child,
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.draw);

  final void Function(Canvas canvas, Rect area) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, Offset.zero & size);

  @override
  bool shouldRepaint(_ScenePainter old) => true;
}

class _CircleClipper extends CustomClipper<Path> {
  const _CircleClipper(this.radius);

  final double? radius;

  @override
  Path getClip(Size size) {
    final path = Path();
    if (radius case final radius?) {
      path.addOval(
        Rect.fromCircle(center: size.center(Offset.zero), radius: radius),
      );
    } else {
      path.addRect(Offset.zero & size);
    }
    return path;
  }

  @override
  bool shouldReclip(_CircleClipper old) => old.radius != radius;
}

class _PhoneView extends StatelessWidget {
  const _PhoneView(
    this.projectId, {
    required this.layer,
    required this.media,
    required this.isActive,
  });

  final int projectId;
  final PictureLayer layer;
  final MediaItem? media;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final phone = PhoneShape(layer.rect);
    final isFramed = layer.isFramed;

    return Stack(
      children: [
        if (isFramed)
          Positioned.fill(
            child: CustomPaint(
              painter: _ScenePainter((canvas, _) => phone.paintBody(canvas)),
            ),
          ),
        Positioned.fromRect(
          rect: isFramed ? phone.screen : layer.rect,
          child: ClipRRect(
            borderRadius: isFramed
                ? BorderRadius.all(phone.screenRadius)
                : BorderRadius.zero,
            child: _picture(context, layer.segment.clip!),
          ),
        ),
        if (isFramed)
          Positioned.fill(
            child: CustomPaint(
              painter: _ScenePainter((canvas, _) => phone.paintGlass(canvas)),
            ),
          ),
      ],
    );
  }

  Widget _picture(BuildContext context, TimelineClip clip) {
    final path = media?.path;
    if (path == null || !File(path).existsSync()) {
      final c = context.reji;
      return ColoredBox(
        color: c.panel,
        child: Icon(Icons.videocam_off_outlined, color: c.textMuted),
      );
    }
    if (media?.kind == MediaKind.image) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
      );
    }
    return ClipPlayback(
      projectId,
      clip: clip,
      path: path,
      entry: layer.segment.entry,
      isActive: isActive,
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..style = PaintingStyle.stroke;
    final outline = Path()..addRect(Offset.zero & size);
    for (final metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 6) {
        canvas.drawPath(metric.extractPath(at, at + 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => false;
}
