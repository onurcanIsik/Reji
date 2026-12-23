import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../../core/failure.dart';
import '../../../core/models/shot.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/i_storage_service.dart';
import '../../../core/services/storage_service.dart';
import '../../production/repo/production_repo.dart';
import '../services/i_shot_service.dart';

typedef ShotSet = ({
  List<Shot> shots,

  /// Recordings and pictures.
  List<MediaItem> media,
  VideoLanguage language,

  /// The user's choice for headlines.
  String font,

  /// Stores that the app is made for.
  List<ShotSize> sizes,
});

class ShotsRepo {
  const ShotsRepo(this._storage, this._production);

  final IStorageService _storage;
  final ProductionRepo _production;

  Future<Either<Failure, ShotSet>> getShots(int projectId) =>
      _storage.run((db) async {
        final project = (await db.rawQuery(
          '''
          SELECT projects.language, apps.platforms, apps.font
          FROM projects JOIN apps ON apps.id = projects.app_id
          WHERE projects.id = ?
          ''',
          [projectId],
        )).single;
        final rows = await db.query(
          'shots',
          where: 'project_id = ?',
          whereArgs: [projectId],
          orderBy: 'position, id',
        );
        final platforms = jsonDecode(project['platforms']! as String) as List;
        final media = await _production.getMedia(db, projectId);
        return (
          shots: [for (final row in rows) Shot.fromRow(row)],
          media: [
            for (final item in media)
              if (!item.kind.isAudio) item,
          ],
          language: VideoLanguage.values.byName(project['language']! as String),
          font: ShotFont.known(project['font']! as String),
          sizes: [
            ShotSize.appStore,
            if (platforms.contains('Android')) ShotSize.googlePlay,
          ],
        );
      });

  /// Writes only the given images, so that the user and Claude can work at the
  /// same time.
  Future<Either<Failure, Unit>> save(
    int projectId, {
    Iterable<Shot> put = const [],
    Iterable<String> remove = const [],
  }) => _storage.run(
    (db) => db.transaction((db) async {
      for (final id in remove) {
        await db.delete(
          'shots',
          where: 'project_id = ? AND id = ?',
          whereArgs: [projectId, id],
        );
      }
      for (final shot in put) {
        await db.insert('shots', {
          'project_id': projectId,
          'id': shot.id,
          'position': shot.position,
          'language': shot.language.name,
          'design': shot.design,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await db.rawUpdate(
        '''
        UPDATE projects SET frame_count = (
          SELECT COUNT(*) FROM shots WHERE project_id = ?1
        ) WHERE id = ?1 AND output = ?2
        ''',
        [projectId, VideoOutput.storeShots.name],
      );
      return unit;
    }),
  );

  /// Saves every image for every store, each store in a folder of its own.
  /// Stops when [onProgress] returns false.
  static Future<void> exportAll(
    IShotService service,
    int projectId,
    ShotSet set,
    String folder, {
    bool Function(double progress)? onProgress,
  }) async {
    final total = set.shots.length * set.sizes.length;
    var done = 0;
    for (final size in set.sizes) {
      for (final shot in set.shots) {
        await service.export(
          projectId,
          shot,
          size,
          set.media,
          p.join(folder, size.folder, fileName(set.shots, shot)),
        );
        if (onProgress?.call(++done / total) == false) return;
      }
    }
  }

  /// The name of an exported image, such as `tr-01.png`.
  static String fileName(List<Shot> shots, Shot shot) {
    final same = shots.where((s) => s.language == shot.language).toList();
    final number = same.indexWhere((s) => s.id == shot.id) + 1;
    return '${shot.language.name}-${'$number'.padLeft(2, '0')}.png';
  }
}
