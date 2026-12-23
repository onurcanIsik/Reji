import 'dart:convert';

import 'package:dartz/dartz.dart';

import '../../../core/failure.dart';
import '../../../core/models/app_profile.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/i_storage_service.dart';
import '../../../core/services/storage_service.dart';
import '../../production/repo/production_repo.dart';

class AppsRepo {
  const AppsRepo(this._storage);

  final IStorageService _storage;

  Future<Either<Failure, List<AppProfile>>> getApps() => _storage.run((
    db,
  ) async {
    final rows = await db.query('apps', orderBy: 'id');
    final media = await db.rawQuery('''
          SELECT media.*, projects.app_id
          FROM media JOIN projects ON projects.id = media.project_id
          ORDER BY media.id DESC
        ''');
    return [
      for (final row in rows)
        _fromRow(row, [
          for (final item in media)
            if (item['app_id'] == row['id']) ProductionRepo.mediaFromRow(item),
        ]),
    ];
  });

  /// Returns the saved app when the folder was added before.
  Future<Either<Failure, AppProfile>> add(AppProject project) =>
      _storage.run((db) async {
        final rows = await db.query(
          'apps',
          where: 'path = ?',
          whereArgs: [project.path],
        );
        if (rows.isNotEmpty) return _fromRow(rows.single);

        final app = AppProfile(id: 0, project: await _withOwnIcon(project));
        final id = await db.insert('apps', _toRow(app));
        return app.copyWith(id: id);
      });

  Future<Either<Failure, Unit>> update(AppProfile app) => _storage.run((
    db,
  ) async {
    await db.update('apps', _toRow(app), where: 'id = ?', whereArgs: [app.id]);
    return unit;
  });

  Future<Either<Failure, AppProfile>> changeProject(
    AppProfile app,
    AppProject project,
  ) async {
    final changed = app.copyWith(project: await _withOwnIcon(project));
    return (await update(changed)).map((_) => changed);
  }

  /// Deletes the app's projects too and returns their ids.
  Future<Either<Failure, List<int>>> delete(AppProfile app) =>
      _storage.run((db) async {
        final projects = await db.query(
          'projects',
          columns: ['id'],
          where: 'app_id = ?',
          whereArgs: [app.id],
        );
        await db.delete('apps', where: 'id = ?', whereArgs: [app.id]);
        await _storage.dropIcon(app.project.iconPath);
        return [for (final row in projects) row['id']! as int];
      });

  Future<AppProject> _withOwnIcon(AppProject project) async => AppProject(
    path: project.path,
    name: project.name,
    platforms: project.platforms,
    iconPath: await _storage.keepIcon(project.iconPath),
  );

  Map<String, Object?> _toRow(AppProfile app) => {
    'path': app.project.path,
    'name': app.project.name,
    'platforms': jsonEncode(app.project.platforms),
    'icon_path': app.project.iconPath,
    'font': app.font,
    'slogan_tr': app.sloganTr,
    'slogan_en': app.sloganEn,
  };

  AppProfile _fromRow(
    Map<String, Object?> row, [
    List<MediaItem> media = const [],
  ]) => AppProfile(
    id: row['id']! as int,
    project: AppProject(
      path: row['path']! as String,
      name: row['name']! as String,
      platforms: (jsonDecode(row['platforms']! as String) as List).cast(),
      iconPath: row['icon_path'] as String?,
    ),
    font: row['font']! as String,
    sloganTr: row['slogan_tr']! as String,
    sloganEn: row['slogan_en']! as String,
    media: [
      for (final item in media)
        if (!item.kind.isAudio) item,
    ],
  );
}
