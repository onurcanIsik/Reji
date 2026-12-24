import 'package:dartz/dartz.dart';

import '../../../core/failure.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/project.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/i_storage_service.dart';
import '../../../core/services/storage_service.dart';
import '../../production/repo/production_repo.dart';

class HomeRepo {
  const HomeRepo(this._storage);

  final IStorageService _storage;

  static const _select = '''
    SELECT projects.*, apps.name AS app, apps.icon_path
    FROM projects JOIN apps ON apps.id = projects.app_id
  ''';

  Future<Either<Failure, List<Project>>> getProjects() =>
      _storage.run((db) async {
        final rows = await db.rawQuery('$_select ORDER BY projects.id DESC');
        final covers = <int, MediaItem>{};
        for (final row in await db.query('media', orderBy: 'id')) {
          final item = ProductionRepo.mediaFromRow(row);
          if (item.kind.isAudio) continue;
          covers.putIfAbsent(row['project_id']! as int, () => item);
        }
        return [for (final row in rows) _fromRow(row, covers[row['id']])];
      });

  Future<Either<Failure, Project>> create(int appId, VideoBrief brief) =>
      _storage.run((db) async {
        final isShots = brief.output == VideoOutput.storeShots;
        final earlier = await db.query(
          'projects',
          columns: ['id'],
          where: 'app_id = ? AND (output = ?) = ?',
          whereArgs: [appId, VideoOutput.storeShots.name, isShots ? 1 : 0],
        );
        final title = isShots
            ? L10n.current.shotsProjectTitle(brief.app.name)
            : L10n.current.newVideoTitle(brief.app.name);
        final id = await db.insert('projects', {
          'app_id': appId,
          'title': earlier.isEmpty ? title : '$title ${earlier.length + 1}',
          'output': brief.output.name,
          'language': brief.language.name,
          'narration': brief.narration.name,
          'note': brief.note,
          'status': ProjectStatus.recording.name,
          'created_at': DateTime.now().millisecondsSinceEpoch,
        });
        final rows = await db.rawQuery('$_select WHERE projects.id = ?', [id]);
        return _fromRow(rows.single);
      });

  Future<Either<Failure, Unit>> setStatus(int id, ProjectStatus status) =>
      _storage.run((db) async {
        await db.update(
          'projects',
          {'status': status.name},
          where: 'id = ?',
          whereArgs: [id],
        );
        return unit;
      });

  Future<Either<Failure, Unit>> delete(int id) => _storage.run((db) async {
    await db.delete('projects', where: 'id = ?', whereArgs: [id]);
    return unit;
  });

  Project _fromRow(Map<String, Object?> row, [MediaItem? cover]) {
    final output = VideoOutput.values.byName(row['output']! as String);
    final language = VideoLanguage.values.byName(row['language']! as String);
    return Project(
      id: row['id']! as int,
      title: row['title']! as String,
      app: row['app']! as String,
      iconPath: row['icon_path'] as String?,
      cover: cover,
      output: output,
      language: language,
      status: ProjectStatus.values.byName(row['status']! as String),
      duration: Duration(milliseconds: row['duration_ms']! as int),
      frameCount: row['frame_count'] as int?,
    );
  }
}
