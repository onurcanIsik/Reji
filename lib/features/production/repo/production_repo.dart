import 'package:dartz/dartz.dart';
import 'package:reji_core/reji_core.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/constants/production_strings.dart';
import '../../../core/failure.dart';
import '../../../core/models/production_step.dart';
import '../../../core/models/project.dart';
import '../../../core/models/timeline.dart';
import '../../../core/services/i_storage_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/time_format.dart';
import 'production_state.dart';

class ProductionRepo {
  const ProductionRepo(this._storage);

  final IStorageService _storage;

  Future<Either<Failure, ProductionState>> getProduction(int projectId) =>
      _storage.run((db) async {
        final projects = await db.query(
          'projects',
          columns: ['paused'],
          where: 'id = ?',
          whereArgs: [projectId],
        );
        final steps = {
          for (final row in await db.query(
            'steps',
            where: 'project_id = ?',
            whereArgs: [projectId],
          ))
            row['stage']! as String: row,
        };
        final activity = await db.query(
          'activity',
          where: 'project_id = ?',
          whereArgs: [projectId],
          orderBy: 'id',
        );
        final clips = await getMedia(db, projectId);
        return ProductionState(
          isPaused: projects.firstOrNull?['paused'] == 1,
          steps: [
            for (final stage in ProductionStage.values)
              switch (steps[stage.name]) {
                final row? => ProductionStep(
                  stage,
                  status: StepStatus.values.byName(row['status']! as String),
                  detail: row['detail']! as String,
                ),
                null => ProductionStep(stage),
              },
          ],
          clips: clips,
          activity: [
            for (final row in activity)
              ActivityEntry(
                clockTime(
                  DateTime.fromMillisecondsSinceEpoch(
                    row['created_at']! as int,
                  ),
                ),
                row['message']! as String,
                row['source'] as String? ?? ProductionStrings.you,
              ),
          ],
        );
      });

  Future<List<MediaItem>> getMedia(DatabaseExecutor db, int projectId) async {
    final rows = await db.query(
      'media',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'id',
    );
    return [for (final row in rows) mediaFromRow(row)];
  }

  static MediaItem mediaFromRow(Map<String, Object?> row) => MediaItem(
    name: row['name']! as String,
    kind: MediaKind.values.byName(row['kind']! as String),
    path: row['path']! as String,
    length: switch (row['length_ms']) {
      final int length => Duration(milliseconds: length),
      _ => null,
    },
  );

  /// A finished edit opens in the editor from then on.
  Future<Either<Failure, Unit>> setStep(
    int projectId,
    ProductionStage stage,
    StepStatus status,
    String detail,
  ) => _storage.run((db) async {
    await db.insert('steps', {
      'project_id': projectId,
      'stage': stage.name,
      'status': status.name,
      'detail': detail,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    if (stage == ProductionStage.edit && status == StepStatus.done) {
      await db.update(
        'projects',
        {'status': ProjectStatus.draft.name},
        where: 'id = ?',
        whereArgs: [projectId],
      );
    }
    return unit;
  });

  /// Without a source the entry is a message from the user to Claude.
  Future<Either<Failure, Unit>> log(
    int projectId,
    String message, {
    String? source,
  }) => _storage.run((db) async {
    await db.insert('activity', {
      'project_id': projectId,
      'message': message,
      'source': source,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    return unit;
  });

  Future<Either<Failure, Unit>> saveMedia(int projectId, MediaItem media) =>
      _storage.run((db) async {
        await db.insert('media', {
          'project_id': projectId,
          'name': media.name,
          'kind': media.kind.name,
          'path': media.path,
          'length_ms': media.length?.inMilliseconds,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        return unit;
      });

  Future<Either<Failure, Unit>> dropMedia(int projectId, String name) =>
      _storage.run((db) async {
        await db.delete(
          'media',
          where: 'project_id = ? AND name = ?',
          whereArgs: [projectId, name],
        );
        return unit;
      });

  Future<Either<Failure, Unit>> setPaused(int projectId, bool paused) =>
      _storage.run((db) async {
        await db.update(
          'projects',
          {'paused': paused ? 1 : 0},
          where: 'id = ?',
          whereArgs: [projectId],
        );
        return unit;
      });

  /// Messages that Claude has not seen, marked as read.
  Future<List<String>> takeMessages(Database db, int projectId) async {
    final rows = await db.query(
      'activity',
      columns: ['message'],
      where: 'project_id = ? AND source IS NULL AND is_read = 0',
      whereArgs: [projectId],
      orderBy: 'id',
    );
    await markMessagesRead(db, projectId);
    return [for (final row in rows) row['message']! as String];
  }

  Future<void> markMessagesRead(Database db, int projectId) => db.update(
    'activity',
    {'is_read': 1},
    where: 'project_id = ? AND source IS NULL',
    whereArgs: [projectId],
  );
}
