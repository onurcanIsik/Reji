import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/video_brief.dart';
import 'new_video_repo.dart';
import 'new_video_state.dart';

final newVideoRepoProvider = Provider((ref) => const NewVideoRepo());

/// What the dialog starts with.
typedef NewVideoStart = ({AppProject? app, VideoOutput output});

final newVideoProvider = NotifierProvider.autoDispose
    .family<NewVideoNotifier, NewVideoState, NewVideoStart>(
      NewVideoNotifier.new,
    );

class NewVideoNotifier extends Notifier<NewVideoState> {
  NewVideoNotifier(this.start);

  final NewVideoStart start;

  @override
  NewVideoState build() => NewVideoState(
    path: start.app?.path,
    app: start.app,
    output: start.output,
    narration: start.output == VideoOutput.storeShots
        ? Narration.textOnly
        : Narration.voice,
  );

  Future<void> pickFolder() async {
    final repo = ref.read(newVideoRepoProvider);
    final path = await repo.pickFolder();
    if (path == null) return;
    final result = await repo.inspect(path);
    if (!ref.mounted) return;
    state = result.fold(
      (failure) => state.withProject(path, failure: failure),
      (app) => state.withProject(path, app: app),
    );
  }

  void setOutput(VideoOutput value) => state = state.copyWith(output: value);

  void setLanguage(VideoLanguage value) =>
      state = state.copyWith(language: value);

  void setNarration(Narration value) =>
      state = state.copyWith(narration: value);

  void setNote(String value) => state = state.copyWith(note: value);
}
