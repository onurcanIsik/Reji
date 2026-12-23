import 'dart:math';

import 'package:flutter/material.dart';

import '../models/timeline.dart';
import '../theme/reji_theme.dart';

/// A headline whose words can move on their own. Words between asterisks are
/// shown in the accent colour.
class SceneText {
  SceneText._(this._words, this._size);

  factory SceneText(
    String text, {
    required int? background,
    required double maxHeight,
  }) {
    final key = (text, background, maxHeight);
    if (_cache[key] case final known?) return known;
    if (_cache.length > 40) _cache.clear();
    return _cache[key] = _layout(text, background, maxHeight);
  }

  static final _cache = <(String, int?, double), SceneText>{};

  static const width = 312.0;
  static const _largest = 35.0;
  static const _smallest = 15.0;

  final List<_Word> _words;
  final Size _size;

  static bool isLight(int? background) =>
      background != null && Color(background).computeLuminance() > 0.4;

  static Color accentOn(int? background) {
    if (background == null) return const Color(0xFFFFD166);
    final hsl = HSLColor.fromColor(Color(background));
    final hue = hsl.saturation < 0.12 ? 168.0 : (hsl.hue + 40) % 360;
    return HSLColor.fromAHSL(
      1,
      hue,
      0.92,
      isLight(background) ? 0.36 : 0.74,
    ).toColor();
  }

  static TextStyle _style(double size) => TextStyle(
    fontFamily: RejiText.sans,
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: 1.14,
    letterSpacing: -0.03 * size,
  );

  static SceneText _layout(String text, int? background, double maxHeight) {
    final plain = plainText(text);
    final base = isLight(background) ? const Color(0xFF14161A) : Colors.white;
    final accent = accentOn(background);

    late TextPainter painter;
    late double size;
    for (size = _largest; ; size--) {
      painter = TextPainter(
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        text: TextSpan(text: plain, style: _style(size)),
      )..layout(minWidth: width, maxWidth: width);
      final fits =
          painter.minIntrinsicWidth <= width && painter.height <= maxHeight;
      if (fits || size <= _smallest) break;
      painter.dispose();
    }
    _balance(painter);

    final words = <_Word>[];
    var at = 0;
    var isAccent = false;
    for (final part in text.split(RegExp(r'\s+'))) {
      final word = plainText(part);
      if (part.startsWith('*')) isAccent = true;
      if (word.isNotEmpty) {
        final start = plain.indexOf(word, at);
        at = start + word.length;
        final box = painter
            .getBoxesForSelection(
              TextSelection(baseOffset: start, extentOffset: at),
            )
            .firstOrNull;
        if (box != null) {
          words.add(
            _Word(
              TextPainter(
                textDirection: TextDirection.ltr,
                text: TextSpan(
                  text: word,
                  style: _style(size).copyWith(color: isAccent ? accent : base),
                ),
              )..layout(),
              Offset(box.left, box.top),
            ),
          );
        }
      }
      if (part.replaceAll(RegExp(r'[.,!?:;…]+$'), '').endsWith('*')) {
        isAccent = false;
      }
    }
    final area = painter.size;
    painter.dispose();
    return SceneText._(words, area);
  }

  /// Makes the lines about equally long, so that no word stands alone.
  static void _balance(TextPainter painter) {
    final lines = painter.computeLineMetrics().length;
    if (lines < 2) return;
    var narrow = max(width / 2, painter.minIntrinsicWidth);
    var wide = width;
    while (wide - narrow > 2) {
      final middle = (narrow + wide) / 2;
      painter.layout(maxWidth: middle);
      if (painter.computeLineMetrics().length > lines) {
        narrow = middle;
      } else {
        wide = middle;
      }
    }
    painter.layout(minWidth: wide, maxWidth: wide);
  }

  static String plainText(String text) => text.replaceAll('*', '');

  /// Paints the headline with its middle at [center].
  void paint(Canvas canvas, Offset center, TextEffect effect, double age) {
    final origin = center - _size.center(Offset.zero);
    final letters = _words.fold(0, (sum, word) => sum + word.length);
    // A long text does not take longer than a second to appear.
    final step = min(0.075, 0.6 / max(1, _words.length));
    final speed = max(28.0, letters / 1.1);
    var written = 0;

    for (final (i, word) in _words.indexed) {
      final time = age - i * step;
      final at = origin + word.offset;
      switch (effect) {
        case TextEffect.still:
          word.painter.paint(canvas, at);
        case TextEffect.rise:
          final p = Curves.easeOutCubic.transform((time / 0.45).clamp(0, 1));
          word.paint(canvas, at + Offset(0, 22 * (1 - p)), opacity: p);
        case TextEffect.pop:
          final t = (time / 0.42).clamp(0.0, 1.0);
          word.paint(
            canvas,
            at,
            opacity: (t * 3).clamp(0, 1),
            scale: 0.5 + 0.5 * Curves.easeOutBack.transform(t),
          );
        case TextEffect.type:
          final shown = (age * speed).floor() - written;
          written += word.length;
          if (shown > 0) word.paintStart(canvas, at, shown);
      }
    }
  }
}

class _Word {
  _Word(this.painter, this.offset)
    : length = painter.plainText.characters.length;

  final TextPainter painter;
  final Offset offset;
  final int length;

  void paint(
    Canvas canvas,
    Offset at, {
    required double opacity,
    double scale = 1,
  }) {
    if (opacity <= 0) return;
    final center = at + painter.size.center(Offset.zero);
    canvas.save();
    if (scale != 1) {
      canvas
        ..translate(center.dx, center.dy)
        ..scale(scale)
        ..translate(-center.dx, -center.dy);
    }
    if (opacity < 1) {
      canvas.saveLayer(
        (at & painter.size).inflate(8),
        Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
      );
    }
    painter.paint(canvas, at);
    if (opacity < 1) canvas.restore();
    canvas.restore();
  }

  void paintStart(Canvas canvas, Offset at, int letters) {
    if (letters >= length) return painter.paint(canvas, at);
    final end = painter.getOffsetForCaret(
      TextPosition(
        offset: painter.plainText.characters.take(letters).string.length,
      ),
      Rect.zero,
    );
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(at.dx - 4, at.dy, at.dx + end.dx, at.dy + painter.height),
      );
    painter.paint(canvas, at);
    canvas.restore();
  }
}
