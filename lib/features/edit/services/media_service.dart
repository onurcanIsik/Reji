import 'dart:io';
import 'dart:math';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;

import '../../../core/models/timeline.dart';
import '../../../core/services/i_program_service.dart';
import '../../../core/services/project_folder.dart';
import '../../export/services/i_render_service.dart';
import 'i_media_service.dart';

class MediaService implements IMediaService {
  const MediaService(this._render);

  final IRenderService _render;

  static const _kinds = {
    MediaKind.recording: ['mp4', 'mov', 'm4v'],
    MediaKind.image: ['png', 'jpg', 'jpeg'],
    MediaKind.audio: ['mp3', 'm4a', 'wav', 'aiff', 'aac'],
  };

  @override
  Future<List<String>> pick() async {
    final files = await openFiles(
      acceptedTypeGroups: [
        XTypeGroup(extensions: [..._kinds.values.expand((types) => types)]),
      ],
    );
    return [for (final file in files) file.path];
  }

  @override
  Future<MediaItem?> keep(
    int projectId,
    String path,
    Set<String> takenNames,
  ) async {
    final extension = p.extension(path).toLowerCase().replaceFirst('.', '');
    final kind = _kinds.entries
        .where((entry) => entry.value.contains(extension))
        .firstOrNull
        ?.key;
    if (kind == null) return null;
    try {
      final length = kind == MediaKind.image
          ? null
          : await _render.measure(path);
      if (kind != MediaKind.image && length == null) return null;
      final base = p.basenameWithoutExtension(path);
      var name = '$base.$extension';
      for (var i = 2; takenNames.contains(name); i++) {
        name = '$base $i.$extension';
      }
      final folder = await projectSubfolder(projectId, 'media');
      final copy = await File(path).copy(p.join(folder, name));
      return MediaItem(name: name, kind: kind, path: copy.path, length: length);
    } on ProgramException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<String?> thumbnail(MediaItem item) async {
    final path = item.path;
    if (path == null || item.kind.isAudio || !File(path).existsSync()) {
      return null;
    }
    if (item.kind == MediaKind.image) return path;
    final changed = File(path).lastModifiedSync().millisecondsSinceEpoch;
    final picture = p.join(
      p.dirname(p.dirname(path)),
      'frames',
      '${p.basenameWithoutExtension(path)}-$changed.png',
    );
    if (File(picture).existsSync()) return picture;
    final seconds = (item.length?.inMilliseconds ?? 0) / 1000;
    try {
      await Directory(p.dirname(picture)).create(recursive: true);
      await _render.grabFrame(path, min(1, seconds / 2), picture);
      return picture;
    } on ProgramException {
      return null;
    } on FileSystemException {
      return null;
    }
  }
}
