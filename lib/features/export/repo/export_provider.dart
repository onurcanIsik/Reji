import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/export_strings.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/i_program_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/paths.dart';
import '../../edit/repo/edit_provider.dart';
import '../../production/repo/production_provider.dart';
import '../../settings/repo/settings_provider.dart';
import '../../shots/repo/shots_provider.dart';
import '../../shots/repo/shots_repo.dart';
import '../services/render_service.dart';
import 'export_repo.dart';
import 'export_state.dart';

final exportRepoProvider = Provider(
  (ref) => ExportRepo(
    ref.watch(storageServiceProvider),
    ref.watch(editRepoProvider),
    ref.watch(renderServiceProvider),
  ),
);

/// Keyed by the project.
final exportProvider = NotifierProvider.autoDispose
    .family<ExportNotifier, ExportState, ({int id, String title})>(
      ExportNotifier.new,
    );

class ExportNotifier extends Notifier<ExportState> {
  ExportNotifier(this.project);

  final ({int id, String title}) project;

  StreamSubscription<double>? _render;
  Completer<void>? _rendered;
  bool _isStopped = false;

  ExportRepo get _repo => ref.read(exportRepoProvider);

  @override
  ExportState build() {
    ref.onDispose(() => unawaited(_render?.cancel()));
    Future.microtask(load);
    return ExportState(fileName: fileSlug(project.title));
  }

  /// Tracks that are turned off in the editor stay out of the video.
  Set<TimelineTrack> get _without {
    final editor = editProvider(project.id);
    return ref.read(editor.exists) ? ref.read(editor).disabledTracks : const {};
  }

  Future<void> load() async {
    final edit = await _repo.getEdit(project.id);
    final shots = await ref.read(shotsRepoProvider).getShots(project.id);
    if (!ref.mounted) return;
    state = edit.fold(
      (failure) => state.copyWith(error: () => failure.message),
      (edit) {
        final languages = edit.language == VideoLanguage.both
            ? const [VideoLanguage.tr, VideoLanguage.en]
            : [edit.language];
        final shown = {
          for (final l in languages) l: ExportRepo.clipsIn(edit, l, _without),
        };
        final drafts = {
          for (final item in edit.media)
            if (item.kind == MediaKind.voice) item.name,
        };
        return state.copyWith(
          language: edit.language,
          isBilingual: edit.language == VideoLanguage.both,
          videoLanguages: {
            for (final MapEntry(:key, :value) in shown.entries)
              if (ExportRepo.hasPicture(value)) key,
          },
          shotCount: shots.fold((_) => 0, (set) => set.shots.length),
          hasDraftVoice: shown.values
              .expand((clips) => clips)
              .any((clip) => drafts.contains(clip.mediaName)),
        );
      },
    );
  }

  void setFileName(String value) =>
      state = state.copyWith(fileName: value, files: const []);

  void setResolution(ExportResolution value) =>
      state = state.copyWith(resolution: value, files: const []);

  void setFps(int value) => state = state.copyWith(fps: value, files: const []);

  void setLanguage(VideoLanguage value) =>
      state = state.copyWith(language: value, files: const []);

  Future<void> start() async {
    if (state.isRunning) return;
    // Goes on when the dialog is closed.
    final link = ref.keepAlive();
    _isStopped = false;
    state = state.copyWith(isRunning: true, error: () => null);
    try {
      await _export();
    } on ExportException catch (error) {
      if (ref.mounted && !_isStopped) {
        state = state.copyWith(error: () => error.message);
      }
    } finally {
      if (ref.mounted) {
        state = state.copyWith(
          isRunning: false,
          files: _isStopped || state.error != null ? const [] : null,
        );
      }
      link.close();
    }
  }

  Future<void> _export() async {
    final result = await _repo.getEdit(project.id);
    final edit = result.fold(
      (failure) => throw ExportException(failure.message),
      (edit) => edit,
    );
    final folder = ExportRepo.folderPath(
      (await ref.read(settingsProvider.notifier).saved).outputFolder,
    );
    final slug = fileSlug(state.fileName);
    final base = slug.isEmpty ? 'video' : slug;
    final languages = state.languages;
    final shots = (await ref.read(shotsRepoProvider).getShots(project.id)).fold(
      (failure) => throw ExportException(failure.message),
      (set) => set,
    );
    final sounds = await ref.read(transitionSoundsProvider.future);
    final videos = [
      for (final l in languages)
        ExportRepo.freePath(folder, '$base-${l.name}', '.mp4'),
    ];
    final images = ExportRepo.freePath(
      folder,
      '$base-${ExportStrings.shots}',
      '',
    );
    state = state.copyWith(
      files: [
        for (final path in videos) ExportFile(path.split('/').last),
        if (shots.shots.isNotEmpty) ExportFile('${images.split('/').last}/'),
      ],
    );
    final without = _without;
    for (final (i, language) in languages.indexed) {
      await _follow(
        i,
        _repo.exportVideo(
          clips: ExportRepo.clipsIn(edit, language, without),
          media: edit.media,
          width: state.resolution.width,
          fps: state.fps,
          output: videos[i],
          sounds: sounds,
        ),
      );
      if (!ref.mounted || _isStopped) return;
      _setFile(i, 1, videos[i]);
    }
    if (shots.shots.isNotEmpty) {
      await _exportShots(shots, images, languages.length);
      if (!ref.mounted || _isStopped) return;
      _setFile(languages.length, 1, images);
    }
    await _repo.markReady(project.id);
  }

  Future<void> _exportShots(ShotSet set, String folder, int index) async {
    try {
      await ShotsRepo.exportAll(
        ref.read(shotServiceProvider),
        project.id,
        set,
        folder,
        onProgress: (value) {
          _setFile(index, value);
          return ref.mounted && !_isStopped;
        },
      );
    } on ProgramException catch (error) {
      throw ExportException(ExportStrings.failed(error.message));
    } on FileSystemException {
      throw const ExportException(ExportStrings.noFolder);
    }
  }

  Future<void> _follow(int index, Stream<double> progress) {
    final done = _rendered = Completer<void>();
    _setFile(index, 0);
    _render = progress.listen(
      (value) => _setFile(index, value),
      onError: (Object error) {
        if (!done.isCompleted) done.completeError(error);
      },
      onDone: () {
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future;
  }

  void _setFile(int index, double progress, [String? path]) {
    if (!ref.mounted) return;
    state = state.copyWith(
      files: [
        for (final (i, file) in state.files.indexed)
          i == index
              ? ExportFile(file.name, progress: progress, path: path)
              : file,
      ],
    );
  }

  void stop() {
    _isStopped = true;
    unawaited(_render?.cancel());
    if (_rendered case final done? when !done.isCompleted) done.complete();
  }

  Future<void> reveal() async {
    if (state.files.firstOrNull?.path case final path?) {
      await _repo.reveal(path);
    }
  }
}
