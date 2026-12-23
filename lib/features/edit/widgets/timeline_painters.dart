import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/reji_theme.dart';

class RulerPainter extends CustomPainter {
  const RulerPainter({
    required this.scale,
    required this.duration,
    required this.lineColor,
    required this.textColor,
  });

  final double scale;
  final double duration;
  final Color lineColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = lineColor;
    final labelEvery = scale > 140 ? 1 : 3;

    for (var second = 0; second < duration; second++) {
      final x = second * scale;
      if (second > 0) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
      }
      if (second % labelEvery != 0) continue;
      final text = TextPainter(
        text: TextSpan(
          text: '$second',
          style: RejiText.monoSmall.copyWith(color: textColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(x + 6, (size.height - text.height) / 2));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(RulerPainter old) =>
      old.scale != scale || old.duration != duration;
}

class PlayheadPainter extends CustomPainter {
  const PlayheadPainter({required this.x, required this.color});

  final double x;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    canvas.drawRect(Rect.fromLTWH(x - 0.75, 0, 1.5, size.height), paint);
    canvas.drawPath(
      Path()
        ..moveTo(x - 6, 8)
        ..lineTo(x + 6, 8)
        ..lineTo(x + 6, 15)
        ..lineTo(x, 20)
        ..lineTo(x - 6, 15)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(PlayheadPainter old) => old.x != x || old.color != color;
}

/// Draws a fixed pattern until real audio levels are available.
class WaveformPainter extends CustomPainter {
  const WaveformPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeWidth = 1.5;
    final random = Random(7);
    for (var x = 0.0; x < size.width; x += 4) {
      final swell = 0.35 + 0.65 * pow(sin(x / 38), 2);
      final height = size.height * swell * (0.25 + 0.45 * random.nextDouble());
      canvas.drawLine(
        Offset(x, (size.height - height) / 2),
        Offset(x, (size.height + height) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(WaveformPainter old) => old.color != color;
}

class SplitIcon extends StatelessWidget {
  const SplitIcon({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(RejiSize.icon),
    painter: _SplitIconPainter(IconTheme.of(context).color!),
  );
}

class _SplitIconPainter extends CustomPainter {
  const _SplitIconPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(8, 2)
        ..lineTo(8, 14)
        ..moveTo(4.5, 5)
        ..lineTo(1.5, 8)
        ..lineTo(4.5, 11)
        ..moveTo(11.5, 5)
        ..lineTo(14.5, 8)
        ..lineTo(11.5, 11),
      paint,
    );
  }

  @override
  bool shouldRepaint(_SplitIconPainter old) => old.color != color;
}
