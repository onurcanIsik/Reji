import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/models/timeline.dart';
import '../../../core/services/program_service.dart';
import '../../../core/services/storage_service.dart';
import '../../export/services/render_service.dart';
import '../../settings/repo/settings_provider.dart';
import '../services/i_music_service.dart';
import '../services/i_recorder_service.dart';
import '../services/i_voice_service.dart';
import '../services/music_service.dart';
import '../services/natural_voice_service.dart';
import '../services/recorder_service.dart';
import '../services/voice_service.dart';
import 'narration_repo.dart';
import 'production_repo.dart';
import 'production_state.dart';

final productionRepoProvider = Provider(
  (ref) => ProductionRepo(ref.watch(storageServiceProvider)),
);

final recorderServiceProvider = Provider<IRecorderService>(
  (ref) => RecorderService(ref.watch(programServiceProvider)),
);

final voiceServiceProvider = Provider<IVoiceService>(
  (ref) => VoiceService(ref.watch(programServiceProvider)),
);

final naturalVoiceServiceProvider = Provider<INaturalVoiceService>((ref) {
  final service = NaturalVoiceService(ref.watch(programServiceProvider));
  ref.onDispose(service.stop);
  return service;
});

final narrationRepoProvider = Provider(
  (ref) => NarrationRepo(
    ref.watch(settingsRepoProvider),
    ref.watch(naturalVoiceServiceProvider),
    ref.watch(voiceServiceProvider),
    ref.watch(renderServiceProvider),
  ),
);

final musicServiceProvider = Provider<IMusicService>(
  (_) => const MusicService(),
);

/// Files with the transition sounds, made once on this computer.
final transitionSoundsProvider = FutureProvider<Map<TransitionKind, String>>((
  ref,
) async {
  final music = ref.watch(musicServiceProvider);
  try {
    final support = await getApplicationSupportDirectory();
    final folder = Directory(p.join(support.path, 'sounds', 'v1'));
    await folder.create(recursive: true);
    final files = {
      for (final kind in TransitionKind.values)
        kind: p.join(folder.path, '${kind.name}.wav'),
    };
    for (final MapEntry(key: kind, value: path) in files.entries) {
      if (!File(path).existsSync()) await music.makeEffect(kind, path);
    }
    return files;
  } on FileSystemException {
    return const {};
  }
});

/// Keyed by the project id.
final productionProvider = NotifierProvider.autoDispose
    .family<ProductionNotifier, ProductionState, int>(ProductionNotifier.new);

class ProductionNotifier extends Notifier<ProductionState> {
  ProductionNotifier(this.projectId);

  final int projectId;

  @override
  ProductionState build() {
    Future.microtask(load);
    return const ProductionState();
  }

  Future<void> load() async {
    final result = await ref
        .read(productionRepoProvider)
        .getProduction(projectId);
    if (!ref.mounted) return;
    state = result.fold(state.withFailure, (production) => production);
  }
}
