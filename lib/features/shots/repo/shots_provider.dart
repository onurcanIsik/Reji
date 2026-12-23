import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/constants/export_strings.dart';
import '../../../core/constants/shot_strings.dart';
import '../../../core/models/shot.dart';
import '../../../core/models/shot_layouts.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/i_program_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/paths.dart';
import '../../export/repo/export_repo.dart';
import '../../export/services/render_service.dart';
import '../../production/repo/production_provider.dart';
import '../../settings/repo/settings_provider.dart';
import '../services/i_shot_service.dart';
import '../services/shot_service.dart';
import 'shots_repo.dart';
import 'shots_state.dart';

final shotsRepoProvider = Provider(
  (ref) => ShotsRepo(
    ref.watch(storageServiceProvider),
    ref.watch(productionRepoProvider),
  ),
);

final shotServiceProvider = Provider<IShotService>(
  (ref) => ShotService(ref.watch(renderServiceProvider)),
);

/// Keyed by the project id.
final shotsProvider = NotifierProvider.autoDispose
    .family<ShotsNotifier, ShotsState, int>(ShotsNotifier.new);

class ShotsNotifier extends Notifier<ShotsState> {
  ShotsNotifier(this.projectId);

  final int projectId;

  static const _saveDelay = Duration(milliseconds: 350);
  static const _keptHistory = 60;

  late ShotsRepo _repo;
  Timer? _timer;
  Future<void> _saves = Future.value();

  /// What the database has.
  List<Shot> _saved = const [];

  @override
  ShotsState build() {
    _repo = ref.read(shotsRepoProvider);
    ref.onDispose(() {
      if (_timer?.isActive ?? false) unawaited(_save(_latest));
      _timer?.cancel();
    });
    Future.microtask(load);
    return const ShotsState();
  }

  List<Shot> _latest = const [];

  Future<void> load() async {
    if (!ref.mounted || (_timer?.isActive ?? false)) return;
    await _saves;
    final fonts = await ref.read(shotServiceProvider).loadFonts();
    final result = await _repo.getShots(projectId);
    if (!ref.mounted || (_timer?.isActive ?? false)) return;
    state = result.fold(
      (failure) => state.copyWith(error: () => failure.message),
      (set) {
        // Undo must not remove what Claude made.
        final isChanged = state.isLoaded && !listEquals(set.shots, state.all);
        _saved = _latest = set.shots;
        return state.copyWith(
          all: set.shots,
          history: isChanged ? const [] : null,
          media: set.media,
          fonts: fonts,
          font: set.font,
          sizes: set.sizes,
          isBilingual: set.language == VideoLanguage.both,
          language: state.isLoaded || set.language == VideoLanguage.both
              ? null
              : set.language,
          isLoaded: true,
        );
      },
    );
  }

  void setSize(ShotSize size) => state = state.copyWith(size: size);

  void setLanguage(VideoLanguage language) => state = state.copyWith(
    language: language,
    shotId: () => null,
    layerId: () => null,
  );

  void select(String id) =>
      state = state.copyWith(shotId: () => id, layerId: () => null);

  void selectLayer(String? id) => state = state.copyWith(layerId: () => id);

  /// Everything until the next call is undone together.
  void remember() {
    if (state.history.lastOrNull == state.all) return;
    final history = [...state.history, state.all];
    state = state.copyWith(
      history: history.sublist(max(0, history.length - _keptHistory)),
    );
  }

  void undo() {
    if (state.history.isEmpty) return;
    final before = state.history.last;
    state = state.copyWith(
      history: state.history.sublist(0, state.history.length - 1),
    );
    _set(before);
  }

  void _set(List<Shot> shots) {
    _latest = [...shots]..sort((a, b) => a.position.compareTo(b.position));
    state = state.copyWith(all: _latest);
    _timer?.cancel();
    _timer = Timer(_saveDelay, () => _save(_latest));
  }

  Future<void> _save(List<Shot> shots) => _saves = _saves.then((_) async {
    final ids = {for (final shot in shots) shot.id};
    final before = _saved;
    _saved = shots;
    final result = await _repo.save(
      projectId,
      put: shots.where((shot) => !before.contains(shot)),
      remove: [
        for (final shot in before)
          if (!ids.contains(shot.id)) shot.id,
      ],
    );
    if (!ref.mounted) return;
    result.fold(
      (failure) => state = state.copyWith(error: () => failure.message),
      (_) {},
    );
  });

  void _change(Shot shot) =>
      _set([for (final other in state.all) other.id == shot.id ? shot : other]);

  double get _nextPosition =>
      state.all.fold(0.0, (last, shot) => max(last, shot.position)) + 1;

  void add() {
    remember();
    final previous = state.shot;
    final palette = shotPalettes.first;
    final recordings = state.media;
    final used = state.shots.length;
    final shot = buildShot(
      id: newShotId(),
      position: _nextPosition,
      language: state.language,
      layout: ShotLayout.textTop,
      background:
          previous?.background ??
          ShotBackground(color: palette.color, color2: palette.color2),
      textColor: _titleOf(previous)?.color ?? palette.text,
      font: _titleOf(previous)?.font ?? state.font,
      title: ShotStrings.newTitle,
      media: recordings.isEmpty
          ? null
          : recordings[used % recordings.length].name,
      second: 1,
    );
    _set([...state.all, shot]);
    select(shot.id);
  }

  static ShotLayer? _titleOf(Shot? shot) =>
      shot?.layers.where((layer) => layer.kind == LayerKind.text).firstOrNull;

  void duplicate() {
    final shot = state.shot;
    if (shot == null) return;
    remember();
    final index = state.all.indexOf(shot);
    final next = index + 1 < state.all.length
        ? state.all[index + 1].position
        : shot.position + 2;
    final copy = shot.copyWith(
      id: newShotId(),
      position: (shot.position + next) / 2,
    );
    _set([...state.all, copy]);
    select(copy.id);
  }

  void copyToOtherLanguage() {
    final shot = state.shot;
    if (shot == null) return;
    remember();
    final language = shot.language == VideoLanguage.tr
        ? VideoLanguage.en
        : VideoLanguage.tr;
    final copy = shot.copyWith(
      id: newShotId(),
      position: _nextPosition,
      language: language,
    );
    _set([...state.all, copy]);
    state = state.copyWith(
      language: language,
      shotId: () => copy.id,
      layerId: () => null,
    );
  }

  void delete() {
    final shot = state.shot;
    if (shot == null) return;
    remember();
    final shots = state.shots;
    final index = shots.indexOf(shot);
    final neighbour = shots.length < 2
        ? null
        : shots[index == 0 ? 1 : index - 1].id;
    _set([
      for (final other in state.all)
        if (other.id != shot.id) other,
    ]);
    state = state.copyWith(shotId: () => neighbour, layerId: () => null);
  }

  /// Swaps the image with its neighbour.
  void move(int step) {
    final shot = state.shot;
    if (shot == null) return;
    final shots = state.shots;
    final other = shots.elementAtOrNull(max(0, shots.indexOf(shot) + step));
    if (other == null || other == shot) return;
    remember();
    _set([
      for (final s in state.all)
        s.id == shot.id
            ? shot.copyWith(position: other.position)
            : s.id == other.id
            ? other.copyWith(position: shot.position)
            : s,
    ]);
  }

  void changeBackground(ShotBackground background) {
    if (state.shot case final shot?) {
      _change(shot.copyWith(background: background));
    }
  }

  void applyPalette(ShotPalette palette) {
    final shot = state.shot;
    if (shot == null) return;
    remember();
    _change(
      _recolor(
        shot,
        shot.background.copyWith(color: palette.color, color2: palette.color2),
        palette.text,
      ),
    );
  }

  static Shot _recolor(Shot shot, ShotBackground background, int text) =>
      shot.copyWith(
        background: background,
        layers: [
          for (final layer in shot.layers)
            layer.kind == LayerKind.text
                // The alpha of a softer subtitle stays.
                ? layer.copyWith(
                    color: (layer.color & 0xFF000000) | (text & 0x00FFFFFF),
                  )
                : layer,
        ],
      );

  /// Gives every image the look of this one.
  void applyLookToAll() {
    final shot = state.shot;
    if (shot == null) return;
    remember();
    final title = _titleOf(shot);
    _set([
      for (final other in state.all)
        other.id == shot.id
            ? other
            : _recolor(
                other.copyWith(
                  layers: [
                    for (final layer in other.layers)
                      title != null && layer.kind == LayerKind.text
                          ? layer.copyWith(font: title.font)
                          : layer,
                  ],
                ),
                shot.background,
                title?.color ?? 0xFFFFFFFF,
              ),
    ]);
  }

  /// Arranges the image again and keeps its texts and pictures.
  void applyLayout(ShotLayout layout) {
    final shot = state.shot;
    if (shot == null) return;
    remember();
    final texts = [
      for (final layer in shot.layers)
        if (layer.kind == LayerKind.text) layer,
    ];
    final phones = [
      for (final layer in shot.layers)
        if (layer.kind == LayerKind.phone) layer,
    ];
    final fresh = buildShot(
      id: shot.id,
      position: shot.position,
      language: shot.language,
      layout: layout,
      background: shot.background,
      textColor: texts.firstOrNull?.color ?? 0xFFFFFFFF,
      font: texts.firstOrNull?.font ?? 'Inter',
      title: texts.firstOrNull?.text ?? ShotStrings.newTitle,
      subtitle: texts.elementAtOrNull(1)?.text ?? '',
    );
    var phone = phones.length;
    final layers = [
      for (final layer in fresh.layers)
        if (layer.kind == LayerKind.phone)
          _withScreen(
            layer,
            // The front phone is last and keeps the first screen.
            phones.isEmpty ? null : phones[max(0, --phone) % phones.length],
          )
        else
          layer,
      ...texts.skip(2),
      for (final layer in shot.layers)
        if (layer.kind == LayerKind.image) layer,
    ];
    _change(shot.copyWith(layers: layers));
    selectLayer(null);
  }

  ShotLayer _withScreen(ShotLayer layer, ShotLayer? source) => source == null
      ? layer.copyWith(media: () => state.media.firstOrNull?.name)
      : layer.copyWith(
          media: () => source.media,
          second: source.second,
          path: () => source.path,
          hasFrame: source.hasFrame,
          color: source.color,
        );

  void changeLayer(ShotLayer layer) {
    final shot = state.shot;
    if (shot == null) return;
    _change(
      shot.copyWith(
        layers: [
          for (final other in shot.layers) other.id == layer.id ? layer : other,
        ],
      ),
    );
  }

  void _addLayer(ShotLayer layer) {
    final shot = state.shot;
    if (shot == null) return;
    remember();
    _change(shot.copyWith(layers: [...shot.layers, layer]));
    selectLayer(layer.id);
  }

  void addText() {
    final title = _titleOf(state.shot);
    _addLayer(
      ShotLayer(
        id: newShotId(),
        kind: LayerKind.text,
        size: 0.028,
        text: ShotStrings.newText,
        font: title?.font ?? 'Inter',
        weight: 600,
        color: title?.color ?? 0xFFFFFFFF,
      ),
    );
  }

  void addPhone() => _addLayer(
    ShotLayer(
      id: newShotId(),
      kind: LayerKind.phone,
      y: 0.6,
      size: 0.55,
      color: 0xFF3B3D42,
      media: state.media.firstOrNull?.name,
      second: 1,
    ),
  );

  Future<void> addImage() async {
    final path = await _pickImage();
    if (path == null || !ref.mounted) return;
    _addLayer(
      ShotLayer(id: newShotId(), kind: LayerKind.image, size: 0.2, path: path),
    );
  }

  Future<String?> _pickImage() async {
    try {
      return await ref.read(shotServiceProvider).pickImage(projectId);
    } on ProgramException catch (error) {
      _fail(error.message);
    } on FileSystemException {
      _fail(ShotStrings.badImage);
    }
    return null;
  }

  /// Shows a picture from the computer on the selected layer.
  Future<void> replacePicture() async {
    final layer = state.layer;
    final path = await _pickImage();
    if (layer == null || path == null || !ref.mounted) return;
    remember();
    changeLayer(layer.copyWith(path: () => path));
  }

  Future<void> addFont() async {
    try {
      final service = ref.read(shotServiceProvider);
      final family = await service.pickFont();
      if (family == null || !ref.mounted) return;
      final fonts = await service.loadFonts();
      if (!ref.mounted) return;
      state = state.copyWith(fonts: fonts);
      if (state.layer case final layer? when layer.kind == LayerKind.text) {
        remember();
        changeLayer(layer.copyWith(font: family));
      }
    } on ProgramException catch (error) {
      _fail(error.message);
    } on FileSystemException {
      _fail(ShotStrings.badFont);
    }
  }

  void deleteLayer() {
    final (shot, layer) = (state.shot, state.layer);
    if (shot == null || layer == null) return;
    remember();
    _change(
      shot.copyWith(
        layers: [
          for (final other in shot.layers)
            if (other.id != layer.id) other,
        ],
      ),
    );
    selectLayer(null);
  }

  void duplicateLayer() {
    final layer = state.layer;
    if (layer == null) return;
    _addLayer(
      layer.copyWith(id: newShotId(), x: layer.x + 0.04, y: layer.y + 0.03),
    );
  }

  /// Moves the layer to the front with 1, to the back with -1.
  void raiseLayer(int step) {
    final (shot, layer) = (state.shot, state.layer);
    if (shot == null || layer == null) return;
    final layers = [...shot.layers];
    final index = layers.indexOf(layer);
    final target = index + step;
    if (target < 0 || target >= layers.length) return;
    remember();
    layers
      ..removeAt(index)
      ..insert(target, layer);
    _change(shot.copyWith(layers: layers));
  }

  void _fail(String message) {
    if (ref.mounted) state = state.copyWith(error: () => message);
  }

  void clearError() => state = state.copyWith(error: () => null);

  /// Saves one image, or all of them, for every store. Returns the folder.
  Future<String?> export({required bool isAll}) async {
    final shots = isAll ? state.all : [?state.shot];
    if (shots.isEmpty || state.isExporting) return null;
    state = state.copyWith(isExporting: true, error: () => null);
    try {
      final settings = await ref.read(settingsProvider.notifier).saved;
      final title = fileSlug(await _title());
      final folder = ExportRepo.folderPath(settings.outputFolder);
      final name = '${title.isEmpty ? 'app' : title}-${ExportStrings.shots}';
      final target = isAll
          ? ExportRepo.freePath(folder, name, '')
          : p.join(folder, name);
      final service = ref.read(shotServiceProvider);
      if (isAll) {
        await ShotsRepo.exportAll(service, projectId, (
          shots: shots,
          media: state.media,
          language: state.language,
          font: state.font,
          sizes: state.sizes,
        ), target);
        return target;
      }
      final shot = shots.single;
      final file = p.basenameWithoutExtension(
        ShotsRepo.fileName(state.all, shot),
      );
      for (final size in state.sizes) {
        final place = p.join(target, size.folder);
        await service.export(
          projectId,
          shot,
          size,
          state.media,
          ExportRepo.freePath(place, file, '.png'),
        );
      }
      return target;
    } on ProgramException catch (error) {
      _fail(ShotStrings.failed(error.message));
    } on FileSystemException {
      _fail(ExportStrings.noFolder);
    } finally {
      if (ref.mounted) state = state.copyWith(isExporting: false);
    }
    return null;
  }

  Future<String> _title() async {
    final rows = await ref
        .read(storageServiceProvider)
        .run(
          (db) => db.query(
            'projects',
            columns: ['title'],
            where: 'id = ?',
            whereArgs: [projectId],
          ),
        );
    return rows.fold((_) => '', (rows) => rows.single['title']! as String);
  }
}
