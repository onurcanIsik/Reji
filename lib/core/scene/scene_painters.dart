import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/timeline.dart';
import 'scene.dart';
import 'scene_text.dart';

/// A soft gradient made from one colour, with light that drifts over time.
void paintBackdrop(Canvas canvas, Rect area, int argb, [double time = 0]) {
  final color = Color(argb);
  if (color.computeLuminance() < 0.0005) {
    canvas.drawRect(area, Paint()..color = color);
    return;
  }
  Color shade(double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }

  canvas.drawRect(
    area,
    Paint()
      ..shader = ui.Gradient.linear(area.topCenter, area.bottomCenter, [
        shade(0.035),
        shade(-0.05),
      ]),
  );
  for (final (x, y, radius, light, speed) in const [
    (0.15, 0.12, 0.95, 0.14, 0.45),
    (0.95, 0.8, 1.05, 0.1, 0.32),
  ]) {
    final center = Offset(
      area.left + area.width * (x + 0.12 * sin(time * speed)),
      area.top + area.height * (y + 0.05 * cos(time * speed * 1.3)),
    );
    final glow = shade(light);
    canvas.drawRect(
      area,
      Paint()
        ..shader = ui.Gradient.radial(center, area.width * radius, [
          glow.withValues(alpha: 0.75),
          glow.withValues(alpha: 0),
        ]),
    );
  }
}

/// The parts of a phone around its screen.
class PhoneShape {
  PhoneShape(this.rect);

  /// The outside of the phone.
  final Rect rect;

  double get _bezel => rect.width * 0.034;

  Rect get screen => rect.deflate(_bezel);

  Radius get screenRadius => Radius.circular(rect.width * 0.135);

  RRect get _body =>
      RRect.fromRectAndRadius(rect, Radius.circular(rect.width * 0.168));

  void paintBody(Canvas canvas, {Color color = const Color(0xFF3B3D42)}) {
    final w = rect.width;
    canvas.drawRRect(
      _body.shift(Offset(0, w * 0.075)),
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.085),
    );
    final dark = Color.lerp(color, Colors.black, 0.45)!;
    final light = Color.lerp(color, Colors.white, 0.35)!;
    for (final (isLeft, top, length) in const [
      (true, 0.175, 0.035),
      (true, 0.245, 0.065),
      (true, 0.325, 0.065),
      (false, 0.27, 0.105),
    ]) {
      final x = isLeft ? rect.left - w * 0.009 : rect.right - w * 0.006;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x,
            rect.top + rect.height * top,
            w * 0.015,
            rect.height * length,
          ),
          Radius.circular(w * 0.006),
        ),
        Paint()..color = dark,
      );
    }
    canvas
      ..drawRRect(
        _body,
        Paint()
          ..shader = ui.Gradient.linear(
            rect.topLeft,
            rect.bottomRight,
            [light, dark, light, dark],
            const [0, 0.35, 0.65, 1],
          ),
      )
      ..drawRRect(
        _body.deflate(w * 0.011),
        Paint()..color = const Color(0xFF050506),
      );
  }

  /// A thin light on the edge, over the screen.
  void paintGlass(Canvas canvas) => canvas.drawRRect(
    _body.deflate(rect.width * 0.007),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(0.4, rect.width * 0.0025)
      ..color = const Color(0x40FFFFFF),
  );
}

void paintSceneText(Canvas canvas, TextLayer layer, double height) {
  final effect =
      TextEffect.values.asNameMap()[layer.text.effect] ?? TextEffect.rise;
  final maxHeight = height * 0.178;
  if (layer.background == null) {
    final shade = Rect.fromLTWH(0, 0, sceneWidth, height * 0.45);
    final strength = (layer.age / 0.4).clamp(0.0, 1.0);
    canvas.drawRect(
      shade,
      Paint()
        ..shader = ui.Gradient.linear(shade.topCenter, shade.bottomCenter, [
          Color.fromRGBO(0, 0, 0, 0.78 * strength),
          const Color(0x00000000),
        ]),
    );
  }
  SceneText(
    layer.text.label,
    background: layer.background,
    maxHeight: maxHeight,
  ).paint(canvas, Offset(sceneWidth / 2, height * 0.152), effect, layer.age);
}

/// Draws whole frames for the export. [pictureOf] gives the picture of a
/// recording at that moment.
void paintScene(
  Canvas canvas,
  Size size,
  List<SceneLayer> layers,
  ui.Image? Function(PictureLayer layer) pictureOf,
) {
  final scale = size.width / sceneWidth;
  final height = size.height / scale;
  final area = Rect.fromLTWH(0, 0, sceneWidth, height);
  canvas
    ..save()
    ..clipRect(Offset.zero & size)
    ..scale(scale)
    ..drawRect(area, Paint());
  for (final layer in layers) {
    if (layer.opacity <= 0) continue;
    canvas.save();
    if (layer.circle case final radius?) {
      canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: area.center, radius: radius)),
      );
    }
    final isPlain = layer.opacity >= 1 && layer.blur == Offset.zero;
    if (!isPlain) {
      canvas.saveLayer(
        null,
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, layer.opacity)
          ..imageFilter = layer.blur == Offset.zero
              ? null
              : ui.ImageFilter.blur(
                  sigmaX: layer.blur.dx * scale,
                  sigmaY: layer.blur.dy * scale,
                  tileMode: TileMode.decal,
                ),
      );
    }
    canvas.transform(layer.matrix.storage);
    switch (layer) {
      case BackdropLayer(:final color, :final time):
        paintBackdrop(canvas, area, color, time);
      case PictureLayer(:final rect, :final isFramed):
        final picture = pictureOf(layer);
        final phone = PhoneShape(rect);
        if (isFramed) phone.paintBody(canvas);
        if (picture != null) {
          final target = isFramed ? phone.screen : rect;
          canvas.save();
          if (isFramed) {
            canvas.clipRRect(
              RRect.fromRectAndRadius(target, phone.screenRadius),
            );
          } else {
            canvas.clipRect(target);
          }
          paintCover(canvas, picture, target);
          canvas.restore();
        }
        if (isFramed) phone.paintGlass(canvas);
      case TextLayer():
        paintSceneText(canvas, layer, height);
    }
    if (!isPlain) canvas.restore();
    canvas.restore();
  }
  canvas.restore();
}

/// Fills [target] with the picture. What does not fit is cut off.
void paintCover(Canvas canvas, ui.Image picture, Rect target) {
  final size = Size(picture.width.toDouble(), picture.height.toDouble());
  final fitted = applyBoxFit(BoxFit.cover, size, target.size);
  canvas.drawImageRect(
    picture,
    Alignment.topCenter.inscribe(fitted.source, Offset.zero & size),
    target,
    Paint()..filterQuality = FilterQuality.medium,
  );
}
