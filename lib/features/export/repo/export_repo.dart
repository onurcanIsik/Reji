import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:path/path.dart' as p;

import '../../../core/constants/export_strings.dart';
import '../../../core/failure.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/models/video_plan.dart';
import '../../../core/services/i_program_service.dart';
import '../../../core/services/i_storage_service.dart';
import '../../../core/services/storage_service.dart';
import '../../edit/repo/edit_repo.dart';
import '../services/i_render_service.dart';

class ExportRepo {
  const ExportRepo(this._storage, this._edit, this._render);

  final IStorageService _storage;
  final EditRepo _edit;
  final IRenderService _render;

  Future<Either<Failure, Edit>> getEdit(int projectId) =>
      _edit.getEdit(projectId);

  static List<TimelineClip> clipsIn(
    Edit edit,
    VideoLanguage language, [
    Set<TimelineTrack> without = const {},
  ]) => [
    for (final clip in edit.clips)
      if (clip.isIn(language) && !without.contains(clip.track)) clip,
  ];

  static bool hasPicture(List<TimelineClip> clips) =>
      clips.any((clip) => clip.track == TimelineTrack.video) &&
      VideoPlan.durationOf(clips) > 0;

  static String folderPath(String path) => path.startsWith('~')
      ? path.replaceFirst('~', Platform.environment['HOME'] ?? '')
      : path;

  /// Never replaces a file that is already there.
  static String freePath(String folder, String name, String extension) {
    var path = p.join(folder, '$name$extension');
    for (
      var i = 2;
      FileSystemEntity.typeSync(path) != FileSystemEntityType.notFound;
      i++
    ) {
      path = p.join(folder, '$name-$i$extension');
    }
    return path;
  }

  /// Emits the progress. The stream fails with an [ExportException].
  Stream<double> exportVideo({
    required List<TimelineClip> clips,
    required List<MediaItem> media,
    required int width,
    required int fps,
    required String output,
    Map<TransitionKind, String> sounds = const {},
  }) async* {
    try {
      await Directory(p.dirname(output)).create(recursive: true);
    } on FileSystemException {
      throw const ExportException(ExportStrings.noFolder);
    }
    // Errors inside a `yield*` skip the catch clauses around it.
    yield* _render
        .render(
          RenderJob(
            clips: clips,
            media: media,
            width: width,
            fps: fps,
            output: output,
            sounds: sounds,
          ),
        )
        .handleError(
          (Object error) => throw ExportException(
            error is ProgramException
                ? ExportStrings.failed(error.message)
                : ExportStrings.noFolder,
          ),
          test: (error) =>
              error is ProgramException || error is FileSystemException,
        );
  }

  Future<void> markReady(int projectId) => _storage.run(
    (db) => db.update(
      'projects',
      {'status': 'ready'},
      where: 'id = ?',
      whereArgs: [projectId],
    ),
  );

  Future<void> reveal(String path) => Process.run('open', ['-R', path]);
}

class ExportException implements Exception {
  const ExportException(this.message);

  final String message;
}
