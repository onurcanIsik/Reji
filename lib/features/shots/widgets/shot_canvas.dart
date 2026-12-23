import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/models/shot.dart';
import '../../../core/scene/shot_painter.dart';
import '../../../core/theme/reji_theme.dart';
import 'shot_pictures.dart';

enum _Drag { move, resize, width }

/// Shows the image, and moves and resizes its layers.
class ShotCanvas extends HookWidget {
  const ShotCanvas({
    super.key,
    required this.shot,
    required this.size,
    required this.pictures,
    required this.selected,
    required this.onSelect,
    required this.onStart,
    required this.onChanged,
    required this.onDelete,
    required this.onUndo,
    required this.onEditText,
  });

  final Shot shot;
  final ShotSize size;
  final Map<String, ui.Image?> pictures;
  final ShotLayer? selected;
  final ValueChanged<String?> onSelect;

  /// Called before a change that is undone on its own.
  final VoidCallback onStart;
  final ValueChanged<ShotLayer> onChanged;
  final VoidCallback onDelete;
  final VoidCallback onUndo;
  final VoidCallback onEditText;

  static const _grip = 14.0;
  static const _snap = 6.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final focus = useFocusNode();
    final drag = useRef<_Drag?>(null);
    final origin = useRef<({ShotLayer layer, Offset at})?>(null);
    final guides = useState(const (x: <double>[], y: <double>[]));

    return AspectRatio(
      aspectRatio: size.width / size.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final area = constraints.biggest;

          Rect rectOf(ShotLayer layer) =>
              layerRect(layer, area, picture: pictures[layer.id]);

          Offset toLayer(ShotLayer layer, Offset at) {
            final inverse = Matrix4.tryInvert(
              PointerEvent.removePerspectiveTransform(layerMatrix(layer, area)),
            );
            return inverse == null
                ? at
                : MatrixUtils.transformPoint(inverse, at);
          }

          ShotLayer? layerAt(Offset at) => shot.layers.reversed
              .where((layer) => rectOf(layer).contains(toLayer(layer, at)))
              .firstOrNull;

          _Drag? gripAt(Offset at) {
            final layer = selected;
            if (layer == null) return null;
            final rect = rectOf(layer);
            final matrix = layerMatrix(layer, area);
            bool isNear(Offset point) =>
                (MatrixUtils.transformPoint(matrix, point) - at).distance <
                _grip;
            if (layer.kind == LayerKind.text &&
                (isNear(rect.centerLeft) || isNear(rect.centerRight))) {
              return _Drag.width;
            }
            return [
                  rect.topLeft,
                  rect.topRight,
                  rect.bottomLeft,
                  rect.bottomRight,
                ].any(isNear)
                ? _Drag.resize
                : null;
          }

          void move(ShotLayer from, Offset delta) {
            double snap(double value, double extent, Iterable<double> lines) =>
                lines
                    .where((line) => (line - value).abs() * extent < _snap)
                    .firstOrNull ??
                value;
            final others = shot.layers.where((other) => other.id != from.id);
            final rawX = from.x + delta.dx / area.width;
            final rawY = from.y + delta.dy / area.height;
            final x = snap(rawX, area.width, [
              0.5,
              for (final other in others) other.x,
            ]);
            final y = snap(rawY, area.height, [
              0.5,
              for (final other in others) other.y,
            ]);
            guides.value = (x: [if (x != rawX) x], y: [if (y != rawY) y]);
            // A part of the layer always stays reachable.
            onChanged(
              from.copyWith(x: x.clamp(-0.3, 1.3), y: y.clamp(-0.3, 1.3)),
            );
          }

          void resize(ShotLayer from, Offset start, Offset at) {
            final center = Offset(from.x * area.width, from.y * area.height);
            final scale =
                (at - center).distance / max(1, (start - center).distance);
            onChanged(
              from.copyWith(
                size: (from.size * scale).clamp(
                  from.kind == LayerKind.text ? 0.008 : 0.03,
                  from.kind == LayerKind.text ? 0.2 : 2.0,
                ),
                width: from.kind == LayerKind.text
                    ? (from.width * scale).clamp(0.1, 1.2)
                    : null,
              ),
            );
          }

          void nudge(double x, double y) {
            final layer = selected;
            if (layer == null) return;
            onStart();
            onChanged(layer.copyWith(x: layer.x + x, y: layer.y + y));
          }

          return CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.backspace): onDelete,
              const SingleActivator(LogicalKeyboardKey.delete): onDelete,
              const SingleActivator(LogicalKeyboardKey.escape): () =>
                  onSelect(null),
              const SingleActivator(LogicalKeyboardKey.keyZ, meta: true):
                  onUndo,
              for (final (isBig, step) in [(false, 0.002), (true, 0.02)]) ...{
                SingleActivator(
                  LogicalKeyboardKey.arrowLeft,
                  shift: isBig,
                ): () =>
                    nudge(-step, 0),
                SingleActivator(
                  LogicalKeyboardKey.arrowRight,
                  shift: isBig,
                ): () =>
                    nudge(step, 0),
                SingleActivator(LogicalKeyboardKey.arrowUp, shift: isBig): () =>
                    nudge(0, -step),
                SingleActivator(
                  LogicalKeyboardKey.arrowDown,
                  shift: isBig,
                ): () =>
                    nudge(0, step),
              },
            },
            child: Focus(
              focusNode: focus,
              autofocus: true,
              child: Semantics(
                label: l10n.shotsTitle,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  dragStartBehavior: DragStartBehavior.down,
                  onTapUp: (details) {
                    focus.requestFocus();
                    if (gripAt(details.localPosition) == null) {
                      onSelect(layerAt(details.localPosition)?.id);
                    }
                  },
                  onDoubleTapDown: (details) {
                    final layer = layerAt(details.localPosition);
                    if (layer?.kind != LayerKind.text) return;
                    onSelect(layer!.id);
                    onEditText();
                  },
                  onDoubleTap: () {},
                  onPanStart: (details) {
                    focus.requestFocus();
                    final at = details.localPosition;
                    final grip = gripAt(at);
                    final inside =
                        selected != null &&
                        rectOf(selected!).contains(toLayer(selected!, at));
                    final layer = grip != null || inside
                        ? selected
                        : layerAt(at);
                    if (layer == null) return;
                    drag.value = grip ?? _Drag.move;
                    origin.value = (layer: layer, at: at);
                    onSelect(layer.id);
                    onStart();
                  },
                  onPanUpdate: (details) {
                    final from = origin.value;
                    if (from == null) return;
                    final at = details.localPosition;
                    switch (drag.value) {
                      case _Drag.move:
                        move(from.layer, at - from.at);
                      case _Drag.resize:
                        resize(from.layer, from.at, at);
                      case _Drag.width:
                        final half =
                            (toLayer(from.layer, at).dx -
                                    from.layer.x * area.width)
                                .abs();
                        onChanged(
                          from.layer.copyWith(
                            width: (half * 2 / area.width).clamp(0.1, 1.2),
                          ),
                        );
                      case null:
                    }
                  },
                  onPanEnd: (_) {
                    drag.value = origin.value = null;
                    guides.value = const (x: [], y: []);
                  },
                  onPanCancel: () {
                    drag.value = origin.value = null;
                    guides.value = const (x: [], y: []);
                  },
                  child: CustomPaint(
                    size: area,
                    painter: ShotPainter(shot, pictures),
                    foregroundPainter: _SelectionPainter(
                      layer: selected,
                      picture: pictures[selected?.id],
                      guides: guides.value,
                      color: context.reji.accent,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SelectionPainter extends CustomPainter {
  const _SelectionPainter({
    required this.layer,
    required this.picture,
    required this.guides,
    required this.color,
  });

  final ShotLayer? layer;
  final ui.Image? picture;
  final ({List<double> x, List<double> y}) guides;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final x in guides.x) {
      canvas.drawLine(
        Offset(x * size.width, 0),
        Offset(x * size.width, size.height),
        line,
      );
    }
    for (final y in guides.y) {
      canvas.drawLine(
        Offset(0, y * size.height),
        Offset(size.width, y * size.height),
        line,
      );
    }
    final layer = this.layer;
    if (layer == null) return;
    final rect = layerRect(layer, size, picture: picture);
    final matrix = layerMatrix(layer, size);
    Offset at(Offset point) => MatrixUtils.transformPoint(matrix, point);
    final corners = [
      at(rect.topLeft),
      at(rect.topRight),
      at(rect.bottomRight),
      at(rect.bottomLeft),
    ];
    canvas.drawPath(Path()..addPolygon(corners, true), line);
    for (final point in [
      ...corners,
      if (layer.kind == LayerKind.text) ...[
        at(rect.centerLeft),
        at(rect.centerRight),
      ],
    ]) {
      canvas
        ..drawCircle(point, 5, Paint()..color = Colors.white)
        ..drawCircle(point, 5, line);
    }
  }

  @override
  bool shouldRepaint(_SelectionPainter old) =>
      old.layer != layer || old.picture != picture || old.guides != guides;
}
