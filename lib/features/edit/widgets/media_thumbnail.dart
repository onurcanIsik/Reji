import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/timeline.dart';
import '../../../core/theme/reji_theme.dart';
import '../repo/edit_provider.dart';

/// A picture of a recording or an image.
class MediaThumbnail extends ConsumerWidget {
  const MediaThumbnail(this.item, {super.key});

  final MediaItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = ref.watch(thumbnailProvider(item)).value;
    if (path == null) {
      return Icon(Icons.movie_outlined, color: context.reji.textMuted);
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      cacheWidth: 360,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) =>
          Icon(Icons.movie_outlined, color: context.reji.textMuted),
    );
  }
}
