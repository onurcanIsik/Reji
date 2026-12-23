import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/failure.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/i_storage_service.dart';
import '../../../core/services/storage_service.dart';
import '../../production/repo/production_repo.dart';

typedef Edit = ({
  List<MediaItem> media,
  List<TimelineClip> clips,
  VideoLanguage language,
});

class EditRepo {
  const EditRepo(this._storage, this._production);

  final IStorageService _storage;
  final ProductionRepo _production;

  static const maxSeconds = 180.0;
  static const _minLength = 0.3;
  static const _maxText = 120;

  Future<Either<Failure, Edit>> getEdit(int projectId) =>
      _storage.run((db) async {
        final project = (await db.query(
          'projects',
          columns: ['language'],
          where: 'id = ?',
          whereArgs: [projectId],
        )).single;
        return (
          media: await _production.getMedia(db, projectId),
          clips: await _getClips(db, projectId),
          language: VideoLanguage.values.byName(project['language']! as String),
        );
      });

  /// Writes only the given clips, so that the user and Claude can edit at the
  /// same time.
  Future<Either<Failure, Unit>> save(
    int projectId, {
    Iterable<TimelineClip> put = const [],
    Iterable<String> remove = const [],
  }) => _storage.run(
    (db) => db.transaction((db) async {
      for (final id in remove) {
        await _delete(db, projectId, id);
      }
      for (final clip in put) {
        await _put(db, projectId, clip);
      }
      await _saveLength(db, projectId);
      return unit;
    }),
  );

  /// Failures of the methods below are read by Claude.
  Future<Either<Failure, TimelineChange>> add(
    int projectId,
    TimelineClip clip,
  ) => _change(projectId, (_) {
    final id = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    return Right(TimelineChange(after: clip.copyWith(id: id)));
  });

  Future<Either<Failure, TimelineChange>> update(
    int projectId,
    String clipId,
    TimelineClip Function(TimelineClip clip) change,
  ) => _change(
    projectId,
    (clips) => _find(
      clips,
      clipId,
    ).map((clip) => TimelineChange(before: clip, after: change(clip))),
  );

  Future<Either<Failure, TimelineChange>> remove(
    int projectId,
    String clipId,
  ) => _change(
    projectId,
    (clips) => _find(clips, clipId).map((clip) => TimelineChange(before: clip)),
  );

  Future<Either<Failure, TimelineChange>> _change(
    int projectId,
    Either<Failure, TimelineChange> Function(List<TimelineClip> clips) plan,
  ) async {
    final result = await _storage.run(
      (db) => db.transaction((db) async {
        final clips = await _getClips(db, projectId);
        final media = await _production.getMedia(db, projectId);
        final change = plan(clips).flatMap((change) {
          final problem = _check(change.after, clips, media);
          return problem == null
              ? Right<Failure, TimelineChange>(change)
              : Left<Failure, TimelineChange>(ToolFailure(problem));
        });
        await change.fold((_) async {}, (change) async {
          if (change.after case final clip?) {
            await _put(db, projectId, clip);
          } else {
            await _delete(db, projectId, change.before!.id);
          }
          await _saveLength(db, projectId);
        });
        return change;
      }),
    );
    return result.flatMap((change) => change);
  }

  Either<Failure, TimelineClip> _find(List<TimelineClip> clips, String id) {
    final clip = clips.where((clip) => clip.id == id).firstOrNull;
    return clip == null
        ? Left(ToolFailure('There is no clip with id $id.'))
        : Right(clip);
  }

  String? _check(
    TimelineClip? clip,
    List<TimelineClip> clips,
    List<MediaItem> media,
  ) {
    if (clip == null) return null;
    if (clip.start < 0 || clip.end > maxSeconds) {
      return 'The clip must be between 0 and ${maxSeconds.round()} seconds.';
    }
    if (clip.length < _minLength) {
      return 'end must be at least $_minLength seconds after start.';
    }
    if (clip.volume < 0 || clip.volume > 1) return 'volume must be 0 to 1.';
    if (clip.track == TimelineTrack.video) {
      final usable = media.where(
        (item) =>
            item.kind == MediaKind.recording || item.kind == MediaKind.image,
      );
      final item = usable.where((item) => item.name == clip.label).firstOrNull;
      if (item == null) {
        final names = usable.map((item) => item.name).join(', ');
        return 'media must be one of: $names.';
      }
      if (clip.mediaStart < 0) return 'media_start cannot be negative.';
      if (item.length case final length?) {
        final seconds = length.inMilliseconds / 1000;
        if (clip.mediaStart + clip.length > seconds + 0.05) {
          return '${item.name} is $seconds seconds long, too short for this.';
        }
      }
    } else if (clip.track == TimelineTrack.transition) {
      final cut = (clip.start + clip.end) / 2;
      bool isVideo(TimelineClip other) => other.track == TimelineTrack.video;
      final hasCut =
          clips.any((c) => isVideo(c) && (c.end - cut).abs() < 0.05) &&
          clips.any((c) => isVideo(c) && (c.start - cut).abs() < 0.05);
      if (!hasCut) return 'No two video clips meet at $cut seconds.';
    } else if (clip.track == TimelineTrack.text &&
        (clip.label.trim().isEmpty || clip.label.length > _maxText)) {
      return 'text must have 1 to $_maxText characters.';
    }
    final other = clips
        .where((other) => other.id != clip.id && other.overlaps(clip))
        .firstOrNull;
    return other == null
        ? null
        : 'Overlaps with clip ${other.id} (${other.start} - ${other.end}).';
  }

  Future<List<TimelineClip>> _getClips(
    DatabaseExecutor db,
    int projectId,
  ) async {
    final rows = await db.query(
      'clips',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'start_at, id',
    );
    return [
      for (final row in rows)
        TimelineClip(
          id: row['id']! as String,
          track: TimelineTrack.values.byName(row['track']! as String),
          label: row['label']! as String,
          start: row['start_at']! as double,
          end: row['end_at']! as double,
          mediaStart: row['media_start']! as double,
          background: row['background'] as int?,
          language: VideoLanguage.values.asNameMap()[row['language']],
          media: row['media'] as String?,
          volume: row['volume']! as double,
          effect: row['effect'] as String?,
        ),
    ];
  }

  Future<void> _put(DatabaseExecutor db, int projectId, TimelineClip clip) =>
      db.insert('clips', {
        'project_id': projectId,
        'id': clip.id,
        'track': clip.track.name,
        'label': clip.label,
        'start_at': clip.start,
        'end_at': clip.end,
        'media_start': clip.mediaStart,
        'background': clip.background,
        'language': clip.language?.name,
        'media': clip.media,
        'volume': clip.volume,
        'effect': clip.effect,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> _delete(DatabaseExecutor db, int projectId, String id) =>
      db.delete(
        'clips',
        where: 'project_id = ? AND id = ?',
        whereArgs: [projectId, id],
      );

  Future<void> _saveLength(DatabaseExecutor db, int projectId) => db.rawUpdate(
    '''
    UPDATE projects SET duration_ms = (
      SELECT CAST(ROUND(COALESCE(MAX(end_at), 0) * 1000) AS INTEGER)
      FROM clips WHERE project_id = ?1 AND track != 'music'
    ) WHERE id = ?1
    ''',
    [projectId],
  );
}
