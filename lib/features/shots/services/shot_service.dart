import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/shot_strings.dart';
import '../../../core/models/shot.dart';
import '../../../core/models/timeline.dart';
import '../../../core/scene/shot_painter.dart';
import '../../../core/services/i_program_service.dart';
import '../../../core/services/project_folder.dart';
import '../../export/services/i_render_service.dart';
import 'i_shot_service.dart';

class ShotService implements IShotService {
  ShotService(this._render);

  final IRenderService _render;

  static const _images = XTypeGroup(extensions: ['png', 'jpg', 'jpeg', 'webp']);
  static const _fonts = XTypeGroup(extensions: ['ttf', 'otf']);
  static const _kept = 24;

  final _pictures = <String, Future<ui.Image?>>{};
  Future<List<String>>? _loadedFonts;

  @override
  Future<ui.Image?> pictureOf(
    int projectId,
    ShotLayer layer,
    List<MediaItem> media,
  ) async {
    if (layer.path case final path?) return _decode(path);
    final item = media.where((item) => item.name == layer.media).firstOrNull;
    final path = item?.path;
    if (path == null || !File(path).existsSync()) return null;
    if (item!.kind == MediaKind.image) return _decode(path);

    // There is no picture at the very end.
    final last = (item.length?.inMilliseconds ?? 0) / 1000 - 0.1;
    final second = layer.second.clamp(0.0, last < 0 ? 0.0 : last);
    final changed = File(path).lastModifiedSync().millisecondsSinceEpoch;
    final folder = await projectSubfolder(projectId, 'frames');
    final frame = p.join(
      folder,
      '${p.basenameWithoutExtension(path)}-$changed'
      '-${(second * 1000).round()}.png',
    );
    if (!File(frame).existsSync()) {
      await _render.grabFrame(path, second, frame);
    }
    return _decode(frame);
  }

  Future<ui.Image?> _decode(String path) async {
    final file = File(path);
    if (!file.existsSync()) return null;
    final key = '$path-${file.lastModifiedSync().millisecondsSinceEpoch}';
    final known = _pictures.remove(key);
    if (known != null) return _pictures[key] = known;
    if (_pictures.length >= _kept) _pictures.remove(_pictures.keys.first);
    return _pictures[key] = () async {
      try {
        final codec = await ui.instantiateImageCodec(await file.readAsBytes());
        return (await codec.getNextFrame()).image;
      } on Exception {
        return null;
      }
    }();
  }

  @override
  Future<void> export(
    int projectId,
    Shot shot,
    ShotSize size,
    List<MediaItem> media,
    String output,
  ) async {
    await loadFonts();
    final pictures = <String, ui.Image?>{
      for (final layer in shot.layers)
        if (layer.kind != LayerKind.text)
          layer.id: await pictureOf(projectId, layer, media),
    };
    final recorder = ui.PictureRecorder();
    paintShot(
      ui.Canvas(recorder),
      ui.Size(size.width.toDouble(), size.height.toDouble()),
      shot,
      (layer) => pictures[layer.id],
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width, size.height);
    final bytes = await image.toByteData();
    picture.dispose();
    image.dispose();
    await Directory(p.dirname(output)).create(recursive: true);
    await _render.saveOpaque(
      bytes!.buffer.asUint8List(),
      size.width,
      size.height,
      output,
    );
  }

  @override
  Future<String?> pickImage(int projectId) async {
    final file = await openFile(acceptedTypeGroups: const [_images]);
    if (file == null) return null;
    final folder = await projectSubfolder(projectId, 'images');
    final stamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final copy = await File(file.path)
        .copy(p.join(folder, '$stamp-${p.basename(file.path)}'));
    if (await _decode(copy.path) == null) {
      await copy.delete();
      throw const ProgramException(ShotStrings.badImage);
    }
    return copy.path;
  }

  Future<Directory> get _fontFolder async {
    final support = await getApplicationSupportDirectory();
    return Directory(p.join(support.path, 'fonts')).create(recursive: true);
  }

  @override
  Future<List<String>> loadFonts() => _loadedFonts ??= () async {
    final families = <String>[];
    await for (final file in (await _fontFolder).list()) {
      if (file is! File) continue;
      if (await _loadFont(file) case final family?) families.add(family);
    }
    return families..sort();
  }();

  Future<String?> _loadFont(File file) async {
    final family = p.basenameWithoutExtension(file.path);
    try {
      final bytes = await file.readAsBytes();
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
      return family;
    } on Exception {
      return null;
    }
  }

  @override
  Future<String?> pickFont() async {
    final file = await openFile(acceptedTypeGroups: const [_fonts]);
    if (file == null) return null;
    final known = await loadFonts();
    final copy = await File(file.path)
        .copy(p.join((await _fontFolder).path, p.basename(file.path)));
    final family = await _loadFont(copy);
    if (family == null) {
      await copy.delete();
      throw const ProgramException(ShotStrings.badFont);
    }
    _loadedFonts = Future.value(({...known, family}.toList())..sort());
    return family;
  }
}
