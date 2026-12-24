import 'package:flutter/material.dart';

import '../theme/reji_theme.dart';
import 'app_section.dart';

class NavIcon extends StatelessWidget {
  const NavIcon(this.section, {super.key, required this.color});

  final AppSection section;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(RejiSize.icon),
    painter: _NavIconPainter(section, color),
  );
}

class _NavIconPainter extends CustomPainter {
  const _NavIconPainter(this.section, this.color);

  final AppSection section;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    void box(double left, double top, double right, double bottom, double r) =>
        canvas.drawRRect(
          RRect.fromLTRBR(left, top, right, bottom, Radius.circular(r)),
          paint,
        );

    switch (section) {
      case AppSection.projects:
        box(1.7, 3.2, 6.6, 12.8, 0.6);
        box(9.4, 3.2, 14.3, 12.8, 0.6);
      case AppSection.storeShots:
        box(1.7, 1.7, 14.3, 14.3, 1.6);
        box(5.6, 5, 10.4, 14.3, 1.2);
      case AppSection.apps:
        box(1.7, 1.7, 14.3, 14.3, 3);
        line(5.2, 6.4, 9, 6.4);
        line(5.2, 9.8, 10.8, 9.8);
      case AppSection.settings:
        line(1.5, 5, 14.5, 5);
        line(1.5, 11, 14.5, 11);
        line(10.5, 3, 10.5, 7);
        line(5.5, 9, 5.5, 13);
    }
  }

  @override
  bool shouldRepaint(_NavIconPainter old) =>
      old.section != section || old.color != color;
}
