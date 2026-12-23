import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/reji_theme.dart';

class AppIconView extends StatelessWidget {
  const AppIconView({
    super.key,
    required this.name,
    required this.size,
    this.iconPath,
  });

  final String name;
  final double size;
  final String? iconPath;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final fallback = ColoredBox(
      color: c.clipNarration,
      child: Center(
        child: Text(
          name.characters.first,
          style: RejiText.heading.copyWith(
            color: c.onClip,
            fontSize: size * 0.46,
          ),
        ),
      ),
    );

    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.23),
        child: SizedBox.square(
          dimension: size,
          child: switch (iconPath) {
            final path? => Image.file(
              File(path),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            ),
            null => fallback,
          },
        ),
      ),
    );
  }
}
