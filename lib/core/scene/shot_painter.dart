import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/shot.dart';
import 'scene.dart';
import 'scene_painters.dart';

/// Where a layer is before it is turned.
Rect layerRect(ShotLayer layer, Size size, {ui.Image? picture}) {
  final center = Offset(layer.x * size.width, layer.y * size.height);
  switch (layer.kind) {
    case LayerKind.text:
      final painter = layoutLayerText(layer, size);
      final height = painter.height;
      painter.dispose();
      return Rect.fromCenter(
        center: center,
        width: layer.width * size.width,
        height: height,
      );
    case LayerKind.phone:
      final height = layer.size * size.height;
      return Rect.fromCenter(
        center: center,
        width: height * phoneAspect,
        height: height,
      );
    case LayerKind.image:
      final height = layer.size * size.height;
      final aspect = picture == null ? 1.0 : picture.width / picture.height;
      return Rect.fromCenter(
        center: center,
        width: height * aspect,
        height: height,
      );
  }
}

Matrix4 layerMatrix(ShotLayer layer, Size size) {
  final center = Offset(layer.x * size.width, layer.y * size.height);
  final matrix = Matrix4.translationValues(center.dx, center.dy, 0)
    ..rotateZ(layer.turn * pi / 180);
  if (layer.tilt != 0) {
    matrix.multiply(
      Matrix4.identity()
        ..setEntry(3, 2, 0.4 / size.width)
        ..rotateY(layer.tilt * pi / 180),
    );
  }
  return matrix..translateByDouble(-center.dx, -center.dy, 0, 1);
}

TextPainter layoutLayerText(ShotLayer layer, Size size) {
  final fontSize = layer.size * size.height;
  final isVariable = !ShotFont.values.any(
    (font) => font.family == layer.font && !font.isVariable,
  );
  return TextPainter(
    textDirection: TextDirection.ltr,
    textAlign: switch (layer.align) {
      ShotAlign.left => TextAlign.left,
      ShotAlign.center => TextAlign.center,
      ShotAlign.right => TextAlign.right,
    },
    text: TextSpan(
      text: layer.text.isEmpty ? ' ' : layer.text,
      style: TextStyle(
        fontFamily: layer.font,
        fontSize: fontSize,
        height: layer.lineHeight,
        fontWeight: FontWeight.values[(layer.weight ~/ 100 - 1).clamp(0, 8)],
        fontVariations: isVariable
            ? [FontVariation('wght', layer.weight.toDouble())]
            : null,
        letterSpacing: layer.weight >= 600 ? -0.022 * fontSize : 0,
        color: Color(layer.color),
      ),
    ),
  )..layout(
    minWidth: layer.width * size.width,
    maxWidth: layer.width * size.width,
  );
}

void paintShotBackground(Canvas canvas, Rect area, ShotBackground background) {
  final angle = background.angle * pi / 180;
  final direction = Offset(cos(angle), sin(angle));
  final reach =
      (area.width * direction.dx.abs() + area.height * direction.dy.abs()) / 2;
  canvas.drawRect(
    area,
    Paint()
      ..shader = ui.Gradient.linear(
        area.center - direction * reach,
        area.center + direction * reach,
        [Color(background.color), Color(background.color2)],
      ),
  );
  if (!background.hasGlow) return;
  for (final (x, y, radius, alpha) in const [
    (0.12, 0.08, 0.9, 0.2),
    (0.95, 0.62, 1.0, 0.13),
  ]) {
    canvas.drawRect(
      area,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(area.width * x, area.height * y),
          area.width * radius,
          [
            Colors.white.withValues(alpha: alpha),
            Colors.white.withValues(alpha: 0),
          ],
        ),
    );
  }
}

void paintShot(
  Canvas canvas,
  Size size,
  Shot shot,
  ui.Image? Function(ShotLayer layer) pictureOf,
) {
  canvas
    ..save()
    ..clipRect(Offset.zero & size);
  paintShotBackground(canvas, Offset.zero & size, shot.background);
  for (final layer in shot.layers) {
    final picture = pictureOf(layer);
    final rect = layerRect(layer, size, picture: picture);
    canvas.save();
    if (layer.opacity < 1) {
      canvas.saveLayer(
        null,
        Paint()..color = Color.fromRGBO(0, 0, 0, layer.opacity),
      );
    }
    canvas.transform(layerMatrix(layer, size).storage);
    switch (layer.kind) {
      case LayerKind.text:
        layoutLayerText(layer, size)
          ..paint(canvas, rect.topLeft)
          ..dispose();
      case LayerKind.phone:
        _paintPhone(canvas, layer, rect, picture);
      case LayerKind.image:
        if (picture == null) {
          _paintMissing(canvas, rect);
        } else {
          final radius = Radius.circular(
            min(rect.width, rect.height) / 2 * layer.radius,
          );
          canvas
            ..save()
            ..clipRRect(RRect.fromRectAndRadius(rect, radius));
          paintCover(canvas, picture, rect);
          canvas.restore();
        }
    }
    if (layer.opacity < 1) canvas.restore();
    canvas.restore();
  }
  canvas.restore();
}

void _paintPhone(Canvas canvas, ShotLayer layer, Rect rect, ui.Image? picture) {
  final phone = PhoneShape(rect);
  final screen = layer.hasFrame ? phone.screen : rect;
  if (layer.hasFrame) {
    phone.paintBody(canvas, color: Color(layer.color));
  } else {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.shift(Offset(0, rect.width * 0.05)),
        phone.screenRadius,
      ),
      Paint()
        ..color = const Color(0x4D000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, rect.width * 0.07),
    );
  }
  canvas
    ..save()
    ..clipRRect(RRect.fromRectAndRadius(screen, phone.screenRadius));
  if (picture == null) {
    _paintMissing(canvas, screen);
  } else {
    paintCover(canvas, picture, screen);
  }
  canvas.restore();
  if (layer.hasFrame) phone.paintGlass(canvas);
}

void _paintMissing(Canvas canvas, Rect rect) =>
    canvas.drawRect(rect, Paint()..color = const Color(0xFF2A2E32));
