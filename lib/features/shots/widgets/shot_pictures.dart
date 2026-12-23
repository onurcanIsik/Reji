import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../core/models/shot.dart';
import '../../../core/models/timeline.dart';
import '../../../core/scene/shot_painter.dart';
import '../../../core/services/i_program_service.dart';
import '../services/i_shot_service.dart';

/// The pictures of [shot], by the id of their layer. The old ones stay until
/// the new ones are there.
Map<String, ui.Image?> useShotPictures(
  IShotService service,
  int projectId,
  Shot? shot,
  List<MediaItem> media,
) {
  final pictures = useState(const <String, ui.Image?>{});
  final layers = [
    for (final layer in shot?.layers ?? const <ShotLayer>[])
      if (layer.kind != LayerKind.text) layer,
  ];
  final sources = [
    for (final layer in layers)
      (shot!.id, layer.id, layer.path, layer.media, layer.second),
  ];
  useEffect(() {
    var isCurrent = true;
    // A slider asks for many moments on its way.
    final timer = Timer(const Duration(milliseconds: 60), () async {
      final loaded = <String, ui.Image?>{};
      for (final layer in layers) {
        try {
          loaded[layer.id] = await service.pictureOf(projectId, layer, media);
        } on ProgramException {
          loaded[layer.id] = null;
        }
        if (!isCurrent) return;
      }
      pictures.value = loaded;
    });
    return () {
      isCurrent = false;
      timer.cancel();
    };
  }, [Object.hashAll(sources), media]);
  return pictures.value;
}

class ShotPainter extends CustomPainter {
  const ShotPainter(this.shot, this.pictures);

  final Shot shot;
  final Map<String, ui.Image?> pictures;

  @override
  void paint(Canvas canvas, Size size) =>
      paintShot(canvas, size, shot, (layer) => pictures[layer.id]);

  @override
  bool shouldRepaint(ShotPainter old) =>
      old.shot != shot || old.pictures != pictures;
}

/// A store image that only shows.
class ShotPicture extends HookWidget {
  const ShotPicture({
    super.key,
    required this.service,
    required this.projectId,
    required this.shot,
    required this.size,
    required this.media,
  });

  final IShotService service;
  final int projectId;
  final Shot shot;
  final ShotSize size;
  final List<MediaItem> media;

  @override
  Widget build(BuildContext context) {
    final pictures = useShotPictures(service, projectId, shot, media);
    return AspectRatio(
      aspectRatio: size.width / size.height,
      child: RepaintBoundary(
        child: CustomPaint(painter: ShotPainter(shot, pictures)),
      ),
    );
  }
}
