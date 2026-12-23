import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:path/path.dart' as p;

import '../../../core/failure.dart';
import '../../../core/models/shot.dart';
import '../../../core/models/shot_layouts.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/models/video_plan.dart';
import '../../../core/services/i_program_service.dart';
import '../../../core/services/project_folder.dart';
import '../../edit/repo/edit_repo.dart';
import '../../export/repo/export_repo.dart';
import '../../export/services/i_render_service.dart';
import '../../production/repo/narration_repo.dart';
import '../../production/repo/production_repo.dart';
import '../../production/services/i_music_service.dart';
import '../../shots/repo/shots_repo.dart';
import '../../shots/services/i_shot_service.dart';

/// The change on the timeline, and more for Claude to read.
typedef StudioResult = ({TimelineChange? change, Map<String, Object?> details});

/// The MCP commands that make sounds and pictures.
class StudioTools {
  const StudioTools({
    required this.edit,
    required this.production,
    required this.narration,
    required this.render,
    required this.music,
    required this.shots,
    required this.pictures,
    required this.transitionSounds,
  });

  final EditRepo edit;
  final ProductionRepo production;
  final NarrationRepo narration;
  final IRenderService render;
  final IMusicService music;
  final ShotsRepo shots;
  final IShotService pictures;
  final Future<Map<TransitionKind, String>> Function() transitionSounds;

  static const _maxSpeech = 400;
  static final _color = RegExp(r'^#[0-9a-fA-F]{6}$');

  static Left<Failure, StudioResult> _fail(String message) =>
      Left(ToolFailure(message));

  Future<Either<Failure, StudioResult>> _guard(
    Future<Either<Failure, StudioResult>> Function() work,
  ) async {
    try {
      return await work();
    } on ProgramException catch (error) {
      return _fail(error.message);
    } on FileSystemException catch (error) {
      return _fail('$error');
    }
  }

  Either<Failure, StudioResult> _result(
    Either<Failure, TimelineChange> change, [
    Map<String, Object?> details = const {},
  ]) => change.map((change) => (change: change, details: details));

  Future<Either<Failure, StudioResult>> addTransition(
    int id,
    Map<String, dynamic> arguments,
  ) async {
    final at = arguments['at'];
    final seconds = arguments['seconds'] ?? 0.6;
    final volume = arguments['volume'] ?? 1;
    final kind = TransitionKind.values.asNameMap()[arguments['kind']];
    if (at is! num || seconds is! num || volume is! num || kind == null) {
      return _fail('at, seconds, volume or kind is not valid.');
    }
    if (seconds < 0.3 || seconds > 1.5) {
      return _fail('seconds must be 0.3 to 1.5.');
    }
    return _result(
      await edit.add(
        id,
        TimelineClip(
          id: '',
          track: TimelineTrack.transition,
          label: kind.name,
          start: at - seconds / 2,
          end: at + seconds / 2,
          volume: volume.toDouble(),
        ),
      ),
    );
  }

  Future<Either<Failure, StudioResult>> addNarration(
    int id,
    Map<String, dynamic> arguments,
  ) => _guard(() async {
    final text = arguments['text'];
    final start = arguments['start'];
    final language = VideoLanguage.values.asNameMap()[arguments['language']];
    if (text is! String ||
        text.trim().isEmpty ||
        text.length > _maxSpeech ||
        start is! num ||
        language == null ||
        language == VideoLanguage.both) {
      return _fail('text, start or language is not valid.');
    }
    final item = await narration.make(id, text.trim(), language);
    final seconds = item.length!.inMilliseconds / 1000;
    await production.saveMedia(id, item);
    final added = await edit.add(
      id,
      TimelineClip(
        id: '',
        track: TimelineTrack.narration,
        label: text.trim(),
        start: start.toDouble(),
        end: start + seconds,
        language: language,
        media: item.name,
      ),
    );
    return added.fold((failure) async {
      await production.dropMedia(id, item.name);
      await File(item.path!).delete();
      return _fail('The voice is $seconds seconds long. ${failure.message}');
    }, (change) async => _result(Right(change), {'seconds': seconds}));
  });

  Future<Either<Failure, StudioResult>> addMusic(
    int id,
    Map<String, dynamic> arguments,
  ) => _guard(() async {
    final mood = MusicMood.values.asNameMap()[arguments['mood']];
    final volume = arguments['volume'] ?? 0.25;
    if (mood == null || volume is! num) {
      return _fail('mood or volume is not valid.');
    }
    final current = await edit.getEdit(id);
    return current.fold((failure) async => Left(failure), (current) async {
      final end = VideoPlan.durationOf(current.clips);
      if (end == 0) return _fail('Add the video clips first.');
      final name = 'muzik-${mood.name}.wav';
      final path = p.join(await projectSubfolder(id, 'sounds'), name);
      await music.compose(mood, path);
      await production.saveMedia(
        id,
        MediaItem(
          name: name,
          kind: MediaKind.audio,
          path: path,
          length: await render.measure(path),
        ),
      );
      return _result(
        await edit.add(
          id,
          TimelineClip(
            id: '',
            track: TimelineTrack.music,
            label: name,
            start: 0,
            end: end,
            volume: volume.toDouble(),
          ),
        ),
      );
    });
  });

  /// Lets Claude see the finished video.
  Future<Either<Failure, StudioResult>> checkVideo(
    int id,
    Map<String, dynamic> arguments,
  ) => _guard(() async {
    final language = VideoLanguage.values.asNameMap()[arguments['language']];
    if (language == null || language == VideoLanguage.both) {
      return _fail('language must be tr or en.');
    }
    final current = await edit.getEdit(id);
    return current.fold((failure) async => Left(failure), (current) async {
      final clips = ExportRepo.clipsIn(current, language);
      if (!ExportRepo.hasPicture(clips)) return _fail('The video is empty.');
      final folder = await Directory.systemTemp.createTemp('reji_check');
      try {
        final video = p.join(folder.path, 'draft.mp4');
        await render
            .render(
              RenderJob(
                clips: clips,
                media: current.media,
                width: 540,
                fps: 15,
                output: video,
                sounds: await transitionSounds(),
                isDraft: true,
              ),
            )
            .drain<void>();
        final sheet = p.join('.reji', 'video-${language.name}.jpg');
        await render.makeSheet(
          video,
          p.join((await projectFolder(id)).path, 'app', sheet),
        );
        return Right((
          change: null,
          details: {'sheet': sheet, 'seconds': VideoPlan.durationOf(clips)},
        ));
      } finally {
        await folder.delete(recursive: true);
      }
    });
  });

  Future<Either<Failure, StudioResult>> addShot(
    int id,
    Map<String, dynamic> arguments,
  ) => _guard(() async {
    final text = arguments['text'];
    final subtitle = arguments['subtitle'] ?? '';
    final font = arguments['font'];
    final layout = ShotLayout.values
        .asNameMap()[arguments['layout'] ?? ShotLayout.textTop.name];
    final language = VideoLanguage.values.asNameMap()[arguments['language']];
    if (text is! String || text.trim().isEmpty || text.length > 80) {
      return _fail('text must have 1 to 80 characters.');
    }
    if (subtitle is! String || subtitle.length > 120) {
      return _fail('subtitle must have at most 120 characters.');
    }
    if (layout == null) return _fail('layout is not valid.');
    if (font != null && !ShotFont.values.any((known) => known.family == font)) {
      return _fail('font is not valid.');
    }
    if (language == null || language == VideoLanguage.both) {
      return _fail('language must be tr or en.');
    }
    for (final name in ['background', 'background2', 'text_color']) {
      final color = arguments[name];
      if (color == null && name != 'background') continue;
      if (color is! String || !_color.hasMatch(color)) {
        return _fail('$name must be #RRGGBB.');
      }
    }
    int? color(String name) => switch (arguments[name]) {
      final String code => 0xFF000000 | int.parse(code.substring(1), radix: 16),
      _ => null,
    };

    final current = await shots.getShots(id);
    return current.fold((failure) async => Left(failure), (current) async {
      for (final (media, second) in [
        ('media', 'second'),
        if (arguments['media2'] != null) ('media2', 'second2'),
      ]) {
        final name = arguments[media];
        final at = arguments[second];
        final item = current.media
            .where((item) => item.name == name)
            .firstOrNull;
        if (item == null) return _fail('There is no recording $name.');
        final length = (item.length?.inMilliseconds ?? 0) / 1000;
        if (at is! num || at < 0 || at > length) {
          return _fail('$second must be 0 to $length.');
        }
      }
      final shotId = arguments['shot_id'];
      final before = current.shots
          .where((shot) => shot.id == shotId)
          .firstOrNull;
      if (shotId != null && before == null) {
        return _fail('There is no store image with id $shotId.');
      }
      final shot = buildShot(
        id: before?.id ?? newShotId(),
        position:
            before?.position ?? (current.shots.lastOrNull?.position ?? 0) + 1,
        language: language,
        layout: layout,
        background: ShotBackground(
          color: color('background')!,
          color2: color('background2'),
        ),
        textColor: color('text_color') ?? 0xFFFFFFFF,
        title: text.trim(),
        subtitle: subtitle.trim(),
        font: font as String? ?? current.font,
        media: arguments['media'] as String,
        second: (arguments['second'] as num).toDouble(),
        media2: arguments['media2'] as String?,
        second2: (arguments['second2'] as num?)?.toDouble() ?? 0,
      );
      final picture = p.join('.reji', 'shot-${shot.id}.png');
      await pictures.export(
        id,
        shot,
        ShotSize.appStore,
        current.media,
        p.join((await projectFolder(id)).path, 'app', picture),
      );
      final saved = await shots.save(id, put: [shot]);
      return saved.map(
        (_) =>
            (change: null, details: {'shot_id': shot.id, 'picture': picture}),
      );
    });
  });

  Future<Either<Failure, StudioResult>> removeShot(
    int id,
    Map<String, dynamic> arguments,
  ) async {
    final current = await shots.getShots(id);
    return current.fold((failure) async => Left(failure), (current) async {
      final shotId = arguments['shot_id'];
      if (!current.shots.any((shot) => shot.id == shotId)) {
        return _fail('There is no store image with id $shotId.');
      }
      final saved = await shots.save(id, remove: [shotId as String]);
      return saved.map((_) => (change: null, details: const {}));
    });
  }

  /// What Claude reads about the store images.
  Future<List<Map<String, Object?>>> describeShots(int id) async =>
      (await shots.getShots(id)).fold(
        (_) => const [],
        (set) => [
          for (final shot in set.shots)
            {
              'shot_id': shot.id,
              'language': shot.language.name,
              'texts': [
                for (final layer in shot.layers)
                  if (layer.kind == LayerKind.text) layer.text,
              ],
            },
        ],
      );
}
