import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/reji_theme.dart';

/// A mouse pointer with Claude's name on it.
class ClaudePointer extends StatelessWidget {
  const ClaudePointer({
    super.key,
    this.label,
    this.carried,
    this.isPressed = false,
    this.isFlipped = false,
  });

  final String? label;

  /// Name of the thing being dragged.
  final String? carried;
  final bool isPressed;

  /// Puts the label on the left, near the right edge of the window.
  final bool isFlipped;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final action = label;
    final tag = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.accent,
        borderRadius: BorderRadius.circular(RejiRadius.control),
      ),
      child: Text(
        action == null ? AppStrings.claude : '${AppStrings.claude}: $action',
        style: RejiText.caption.copyWith(
          color: c.onAccent,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedScale(
          scale: isPressed ? 0.8 : 1,
          alignment: Alignment.topLeft,
          duration: RejiMotion.fast,
          child: CustomPaint(
            size: const Size(18, 22),
            painter: _ArrowPainter(c.accent),
          ),
        ),
        Transform.translate(
          offset: const Offset(16, 20),
          child: FractionalTranslation(
            translation: Offset(isFlipped ? -1 : 0, 0),
            child: Column(
              crossAxisAlignment: isFlipped
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              spacing: RejiSpace.xs,
              children: [
                tag,
                if (carried case final name?)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.clipVideo,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      name,
                      style: RejiText.caption.copyWith(color: c.onClip),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final arrow = Path()
      ..moveTo(0, 0)
      ..lineTo(0, size.height * 0.86)
      ..lineTo(size.width * 0.3, size.height * 0.66)
      ..lineTo(size.width * 0.86, size.height * 0.64)
      ..close();
    canvas
      ..drawShadow(arrow, Colors.black, 3, false)
      ..drawPath(arrow, Paint()..color = color)
      ..drawPath(
        arrow,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color;
}
