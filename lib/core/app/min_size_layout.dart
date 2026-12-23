import 'dart:math';

import 'package:flutter/material.dart';

/// Lays [child] out at [minSize] or larger and scales it down when the window
/// is smaller, so screens never overflow.
class MinSizeLayout extends StatelessWidget {
  const MinSizeLayout({super.key, required this.minSize, required this.child});

  final Size minSize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final window = media.size;
    if (window.isEmpty) return const SizedBox.shrink();

    final scale = min(
      1.0,
      min(window.width / minSize.width, window.height / minSize.height),
    );
    final size = window / scale;

    return FittedBox(
      child: SizedBox.fromSize(
        size: size,
        child: MediaQuery(
          data: media.copyWith(size: size),
          child: child,
        ),
      ),
    );
  }
}
