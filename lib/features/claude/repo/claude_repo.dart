import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:reji_core/reji_core.dart';

import '../../../core/failure.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/i_storage_service.dart';
import '../../../core/services/storage_service.dart';
import '../../edit/repo/edit_repo.dart';
import '../../production/repo/production_repo.dart';
import '../../production/services/i_recorder_service.dart';
import '../../settings/repo/settings_repo.dart';
import '../../settings/repo/settings_state.dart';
import '../services/i_claude_service.dart';
import 'studio_tools.dart';

/// Answers the MCP commands. Texts here are read by Claude, not by the user.
class ClaudeRepo {
  const ClaudeRepo(
    this._storage,
    this._production,
    this._settings,
    this._recorder,
    this._edit,
    this._studio, {
    this.onEdit,
  });

  final IStorageService _storage;
  final ProductionRepo _production;
  final SettingsRepo _settings;
  final IRecorderService _recorder;
  final EditRepo _edit;
  final StudioTools _studio;

  /// Lets the open editor show a saved change before Claude goes on.
  final Future<void> Function(int projectId, TimelineChange change)? onEdit;

  static const _maxText = 20000;

  /// Marks Claude's own answers in the activity list.
  static const source = 'claude';

  /// Unread messages become the prompt. Without any, Claude starts or goes on.
  Future<Either<Failure, ClaudeRequest>> prepareRun(
    int projectId, {
    bool isNewSession = false,
  }) async {
    final settings = await _settings.getSettings();
    return settings.fold((failure) async => Left(failure), (settings) async {
      final canRead = settings.permissions.contains(ClaudePermission.readCode);
      final source = await _storage.run((db) async {
        final rows = await db.rawQuery(
          '''
          SELECT apps.path
          FROM projects JOIN apps ON apps.id = projects.app_id
          WHERE projects.id = ?
          ''',
          [projectId],
        );
        return rows.single['path']! as String;
      });
      return source.fold((failure) async => Left(failure), (source) async {
        final String folder;
        try {
          folder = canRead
              ? await _recorder.prepare(projectId, source)
              : source;
        } on RecorderException catch (error) {
          return Left(
            ClaudeFailure(
              L10n.current.productionClaudeStoppedWith(error.message),
            ),
          );
        }
        return _createRequest(
          projectId,
          folder: folder,
          canRead: canRead,
          canEdit:
              canRead &&
              settings.permissions.contains(ClaudePermission.useSimulator),
          isNewSession: isNewSession,
        );
      });
    });
  }

  Future<Either<Failure, ClaudeRequest>> _createRequest(
    int projectId, {
    required String folder,
    required bool canRead,
    required bool canEdit,
    required bool isNewSession,
  }) => _storage.run((db) async {
    final row = (await db.query(
      'projects',
      where: 'id = ?',
      whereArgs: [projectId],
    )).single;
    await db.update(
      'projects',
      {'paused': 0},
      where: 'id = ?',
      whereArgs: [projectId],
    );
    final sessionId = isNewSession ? null : row['session_id'] as String?;
    // A new conversation gets every message from get_project.
    final messages = sessionId == null
        ? const <String>[]
        : await _production.takeMessages(db, projectId);
    return ClaudeRequest(
      prompt: sessionId == null
          ? L10n.current.productionStartPrompt(
              row['title']! as String,
              projectId,
            )
          : messages.isEmpty
          ? L10n.current.productionContinuePrompt
          : messages.join('\n\n'),
      folder: folder,
      canReadCode: canRead,
      canEditCopy: canEdit,
      sessionId: sessionId,
    );
  });

  Future<void> saveSession(int projectId, String sessionId) => _storage.run(
    (db) => db.update(
      'projects',
      {'session_id': sessionId},
      where: 'id = ?',
      whereArgs: [projectId],
    ),
  );

  Future<bool> hasUnread(int projectId) async {
    final rows = await _storage.run(
      (db) => db.query(
        'activity',
        where: 'project_id = ? AND source IS NULL AND is_read = 0',
        whereArgs: [projectId],
        limit: 1,
      ),
    );
    return rows.fold((_) => false, (rows) => rows.isNotEmpty);
  }

  Future<Either<Failure, Object?>> call(
    String tool,
    Map<String, dynamic> arguments,
  ) async {
    if (tool == BridgeTool.listProjects) return _listProjects();

    final id = arguments['project_id'];
    if (id is! int) return const Left(ToolFailure('project_id is missing.'));
    final found = await _storage.run(
      (db) => db.query('projects', where: 'id = ?', whereArgs: [id]),
    );
    if (found.fold((_) => false, (rows) => rows.isEmpty)) {
      return Left(ToolFailure('There is no project with id $id.'));
    }

    return switch (tool) {
      BridgeTool.getProject => _getProject(id),
      BridgeTool.setStep => _setStep(id, arguments),
      BridgeTool.logActivity => _logActivity(id, arguments),
      BridgeTool.readMessages => _updates(id),
      BridgeTool.buildDemo => _buildDemo(id),
      BridgeTool.recordScene => _recordScene(id, arguments),
      BridgeTool.getTimeline => _answer(id, const {}),
      BridgeTool.addClip => _addClip(id, arguments),
      BridgeTool.updateClip => _updateClip(id, arguments),
      BridgeTool.removeClip => _removeClip(id, arguments),
      BridgeTool.addTransition => _answerStudio(
        id,
        _studio.addTransition(id, arguments),
      ),
      BridgeTool.addNarration => _answerStudio(
        id,
        _studio.addNarration(id, arguments),
      ),
      BridgeTool.addMusic => _answerStudio(id, _studio.addMusic(id, arguments)),
      BridgeTool.checkVideo => _answerStudio(
        id,
        _studio.checkVideo(id, arguments),
      ),
      BridgeTool.addShot => _answerStudio(id, _studio.addShot(id, arguments)),
      BridgeTool.removeShot => _answerStudio(
        id,
        _studio.removeShot(id, arguments),
      ),
      _ => Future.value(Left(ToolFailure('Unknown tool: $tool'))),
    };
  }

  Future<Either<Failure, Object?>> _listProjects() => _storage.run((db) async {
    final rows = await db.rawQuery('''
      SELECT projects.id, projects.title, apps.name AS app, projects.status
      FROM projects JOIN apps ON apps.id = projects.app_id
      ORDER BY projects.id DESC
    ''');
    return {'projects': rows};
  });

  Future<Either<Failure, Object?>> _getProject(int id) async {
    final settings = await _settings.getSettings();
    final voice = await _studio.narration.kind;
    final shots = await _studio.describeShots(id);
    return settings.fold((failure) async => Left(failure), (settings) {
      final permissions = settings.permissions;
      return _storage.run((db) async {
        final row = (await db.rawQuery(
          '''
          SELECT projects.*, apps.name AS app, apps.path, apps.platforms,
                 apps.slogan_tr, apps.slogan_en
          FROM projects JOIN apps ON apps.id = projects.app_id
          WHERE projects.id = ?
          ''',
          [id],
        )).single;
        final steps = await db.query(
          'steps',
          columns: ['stage', 'status', 'detail'],
          where: 'project_id = ?',
          whereArgs: [id],
        );
        final copy = permissions.contains(ClaudePermission.readCode)
            ? await _recorder.prepare(id, row['path']! as String)
            : null;
        final clips = await db.query(
          'media',
          columns: ['name', 'kind', 'length_ms'],
          where: 'project_id = ?',
          whereArgs: [id],
        );
        final messages = await db.query(
          'activity',
          columns: ['message'],
          where: 'project_id = ? AND source IS NULL',
          whereArgs: [id],
          orderBy: 'id',
        );
        await _production.markMessagesRead(db, id);
        final canRead = permissions.contains(ClaudePermission.readCode);
        return {
          'id': id,
          'title': row['title'],
          'app': {
            'name': row['app'],
            'path': copy,
            'original_path': canRead ? row['path'] : null,
            'platforms': jsonDecode(row['platforms']! as String),
            'slogan_tr': row['slogan_tr'],
            'slogan_en': row['slogan_en'],
          },
          'brief': {
            'output': row['output'],
            'language': row['language'],
            'narration': settings.voice == VoiceOption.off
                ? Narration.textOnly.name
                : row['narration'],
            'note': row['note'],
          },
          'voice': switch (voice) {
            null => 'off',
            MediaKind.speech => 'natural',
            _ => 'draft',
          },
          'permissions': {
            'read_code': canRead,
            'use_simulator': permissions.contains(
              ClaudePermission.useSimulator,
            ),
            'skip_script_review': permissions.contains(
              ClaudePermission.skipScriptReview,
            ),
          },
          'paused': row['paused'] == 1,
          'steps': steps,
          'clips': clips,
          'store_images': shots,
          'user_messages': [for (final row in messages) row['message']],
        };
      });
    });
  }

  Future<Either<Failure, Object?>> _setStep(
    int id,
    Map<String, dynamic> arguments,
  ) async {
    final stage = ProductionStage.values.asNameMap()[arguments['step']];
    final status = StepStatus.values.asNameMap()[arguments['status']];
    final detail = arguments['detail'];
    if (stage == null || status == null || !_isText(detail)) {
      return const Left(ToolFailure('step, status or detail is not valid.'));
    }
    final saved = await _production.setStep(
      id,
      stage,
      status,
      detail as String,
    );
    return saved.fold((failure) => Left(failure), (_) => _updates(id));
  }

  Future<Either<Failure, Object?>> _logActivity(
    int id,
    Map<String, dynamic> arguments,
  ) async {
    final message = arguments['message'];
    if (!_isText(message)) {
      return const Left(ToolFailure('message is empty or too long.'));
    }
    final saved = await _production.log(
      id,
      message as String,
      source: BridgeTool.logActivity,
    );
    return saved.fold((failure) => Left(failure), (_) => _updates(id));
  }

  Future<Either<Failure, Object?>> _buildDemo(int id) =>
      _withSimulator(id, () async {
        await _recorder.build(id);
        return {'built': true};
      });

  Future<Either<Failure, Object?>> _recordScene(
    int id,
    Map<String, dynamic> arguments,
  ) async {
    final scene = arguments['scene'];
    final language = arguments['language'];
    if (scene is! String || (language != 'tr' && language != 'en')) {
      return const Left(ToolFailure('scene or language is not valid.'));
    }
    return _withSimulator(id, () async {
      final recording = await _recorder.record(id, scene, language as String);
      final saved = await _production.saveMedia(id, recording.clip);
      return saved.fold((failure) => throw RecorderException(failure.message), (
        _,
      ) {
        return {
          'clip': recording.clip.name,
          'seconds': recording.clip.length!.inMilliseconds / 1000,
          'sheet': recording.sheet,
        };
      });
    });
  }

  Future<Either<Failure, Object?>> _addClip(
    int id,
    Map<String, dynamic> arguments,
  ) async {
    final isVideo = arguments['track'] == TimelineTrack.video.name;
    final label = arguments[isVideo ? 'media' : 'text'];
    final start = arguments['start'];
    final end = arguments['end'];
    if (!isVideo && arguments['track'] != TimelineTrack.text.name) {
      return const Left(ToolFailure('track must be video or text.'));
    }
    if (label is! String || start is! num || end is! num) {
      return Left(
        ToolFailure('${isVideo ? 'media' : 'text'}, start or end is missing.'),
      );
    }
    final clip = TimelineClip(
      id: '',
      track: isVideo ? TimelineTrack.video : TimelineTrack.text,
      label: label,
      start: start.toDouble(),
      end: end.toDouble(),
    );
    final problem = _checkContent(clip.track, arguments);
    if (problem != null) return Left(problem);
    return _show(id, await _edit.add(id, _merge(clip, arguments)));
  }

  Future<Either<Failure, Object?>> _updateClip(
    int id,
    Map<String, dynamic> arguments,
  ) async {
    final timeline = await _edit.getEdit(id);
    return timeline.fold((failure) async => Left(failure), (timeline) async {
      final clip = timeline.clips
          .where((clip) => clip.id == arguments['clip_id'])
          .firstOrNull;
      final problem = clip == null
          ? ToolFailure('There is no clip with id ${arguments['clip_id']}.')
          : _checkContent(clip.track, arguments);
      if (problem != null) return Left(problem);
      return _show(
        id,
        await _edit.update(id, clip!.id, (clip) => _merge(clip, arguments)),
      );
    });
  }

  Future<Either<Failure, Object?>> _removeClip(
    int id,
    Map<String, dynamic> arguments,
  ) async => _show(id, await _edit.remove(id, '${arguments['clip_id']}'));

  Future<Either<Failure, Object?>> _show(
    int id,
    Either<Failure, TimelineChange> result,
  ) => result.fold((failure) async => Left(failure), (change) async {
    await onEdit?.call(id, change);
    return _answer(id, {if (change.after case final clip?) 'clip_id': clip.id});
  });

  Future<Either<Failure, Object?>> _answerStudio(
    int id,
    Future<Either<Failure, StudioResult>> work,
  ) async =>
      (await work).fold((failure) async => Left(failure), (result) async {
        if (result.change case final change?) await onEdit?.call(id, change);
        return _answer(id, {
          if (result.change?.after case final clip?) 'clip_id': clip.id,
          ...result.details,
        });
      });

  static final _color = RegExp(r'^#[0-9a-fA-F]{6}$');

  ToolFailure? _checkContent(
    TimelineTrack track,
    Map<String, dynamic> arguments,
  ) {
    for (final name in ['start', 'end', 'media_start', 'volume']) {
      if (arguments[name] is! num?) {
        return ToolFailure('$name is not a number.');
      }
    }
    for (final name in ['media', 'text', 'background', 'language', 'effect']) {
      if (arguments[name] is! String?) return ToolFailure('$name is not text.');
    }
    final wrong = switch (track) {
      TimelineTrack.video => ['text', 'volume'],
      TimelineTrack.text => ['media', 'media_start', 'background', 'volume'],
      TimelineTrack.narration || TimelineTrack.music => [
        'text',
        'media',
        'media_start',
        'background',
        'effect',
      ],
      TimelineTrack.transition => [
        'text',
        'media',
        'media_start',
        'background',
        'effect',
      ],
    };
    for (final name in wrong) {
      if (arguments[name] != null) {
        return ToolFailure('A ${track.name} clip has no $name.');
      }
    }
    final background = arguments['background'] as String?;
    if (background != null &&
        background != 'none' &&
        !_color.hasMatch(background)) {
      return const ToolFailure('background must be #RRGGBB or none.');
    }
    final effects = track == TimelineTrack.text
        ? TextEffect.values
        : PictureEffect.values;
    final effect = arguments['effect'];
    if (effect != null && !effects.any((known) => known.name == effect)) {
      final names = effects.map((effect) => effect.name).join(', ');
      return ToolFailure('effect must be one of: $names.');
    }
    final language = arguments['language'];
    if (language != null &&
        !VideoLanguage.values.asNameMap().containsKey(language)) {
      return const ToolFailure('language must be tr, en or both.');
    }
    return null;
  }

  TimelineClip _merge(TimelineClip clip, Map<String, dynamic> arguments) {
    final background = arguments['background'] as String?;
    final language = arguments['language'] as String?;
    return clip.copyWith(
      label: (arguments['media'] ?? arguments['text']) as String?,
      start: (arguments['start'] as num?)?.toDouble(),
      end: (arguments['end'] as num?)?.toDouble(),
      mediaStart: (arguments['media_start'] as num?)?.toDouble(),
      volume: (arguments['volume'] as num?)?.toDouble(),
      effect: arguments['effect'] as String?,
      background: switch (background) {
        null => null,
        'none' => () => null,
        final color =>
          () => 0xFF000000 | int.parse(color.substring(1), radix: 16),
      },
      language: switch (language) {
        null => null,
        'both' => () => null,
        final name => () => VideoLanguage.values.byName(name),
      },
    );
  }

  /// Every answer about the edit carries the timeline, because the user can
  /// change it at any moment.
  Future<Either<Failure, Object?>> _answer(
    int id,
    Map<String, Object?> result,
  ) async {
    final timeline = await _edit.getEdit(id);
    return timeline.fold((failure) async => Left(failure), (timeline) async {
      final updates = await _updates(id);
      return updates.map(
        (updates) => {
          ...result,
          'timeline': [for (final clip in timeline.clips) _describe(clip)],
          ...updates! as Map,
        },
      );
    });
  }

  Map<String, Object?> _describe(TimelineClip clip) {
    final isVideo = clip.track == TimelineTrack.video;
    final color = clip.background?.toRadixString(16).substring(2);
    return {
      'id': clip.id,
      'track': clip.track.name,
      switch (clip.track) {
        TimelineTrack.video || TimelineTrack.music => 'media',
        TimelineTrack.transition => 'kind',
        _ => 'text',
      }: clip.label,
      'start': clip.start,
      'end': clip.end,
      if (clip.track != TimelineTrack.video && clip.track != TimelineTrack.text)
        'volume': clip.volume,
      'effect': ?clip.effect,
      if (isVideo) 'media_start': clip.mediaStart,
      if (isVideo) 'background': color == null ? 'none' : '#$color',
      'language': clip.language?.name ?? 'both',
    };
  }

  Future<Either<Failure, Object?>> _withSimulator(
    int id,
    Future<Map<String, Object?>> Function() action,
  ) async {
    final settings = await _settings.getSettings();
    final permissions = settings.fold(
      (_) => const <ClaudePermission>{},
      (settings) => settings.permissions,
    );
    if (!permissions.contains(ClaudePermission.useSimulator)) {
      return const Left(
        ToolFailure('The user did not allow the simulator in Reji settings.'),
      );
    }
    try {
      final result = await action();
      final updates = await _updates(id);
      return updates.map((updates) => {...result, ...updates! as Map});
    } on RecorderException catch (error) {
      return Left(ToolFailure(error.message));
    }
  }

  bool _isText(Object? value) =>
      value is String && value.trim().isNotEmpty && value.length <= _maxText;

  Future<Either<Failure, Object?>> _updates(int id) => _storage.run((db) async {
    final row = (await db.query(
      'projects',
      columns: ['paused'],
      where: 'id = ?',
      whereArgs: [id],
    )).single;
    return {
      'paused': row['paused'] == 1,
      'user_messages': await _production.takeMessages(db, id),
    };
  });
}
