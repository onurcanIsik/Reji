import 'dart:async';
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as p;

import '../../../core/l10n/l10n.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/i_program_service.dart';
import '../../production/repo/production_provider.dart';
import 'settings_provider.dart';

enum VoiceSetup { checking, unsupported, noTools, missing, installing, ready }

class VoiceState extends Equatable {
  const VoiceState({
    this.setup = VoiceSetup.checking,
    this.progress = 0,
    this.isSpeaking = false,
    this.error,
  });

  final VoiceSetup setup;
  final double progress;

  /// Whether a sample is being made.
  final bool isSpeaking;
  final String? error;

  @override
  List<Object?> get props => [setup, progress, isSpeaking, error];
}

/// The natural voice on this Mac.
final voiceProvider = NotifierProvider<VoiceNotifier, VoiceState>(
  VoiceNotifier.new,
);

class VoiceNotifier extends Notifier<VoiceState> {
  StreamSubscription<double>? _download;
  Player? _player;

  @override
  VoiceState build() {
    ref.onDispose(() {
      unawaited(_download?.cancel());
      unawaited(_player?.dispose());
    });
    Future.microtask(check);
    return const VoiceState();
  }

  Future<void> check() async {
    final service = ref.read(naturalVoiceServiceProvider);
    final setup = !await service.isSupported
        ? VoiceSetup.unsupported
        : !await service.hasTools
        ? VoiceSetup.noTools
        : await service.isInstalled
        ? VoiceSetup.ready
        : VoiceSetup.missing;
    if (ref.mounted && _download == null) state = VoiceState(setup: setup);
  }

  void install() {
    if (_download != null) return;
    state = const VoiceState(setup: VoiceSetup.installing);
    String? problem;
    _download = ref
        .read(naturalVoiceServiceProvider)
        .install()
        .listen(
          (progress) => state = VoiceState(
            setup: VoiceSetup.installing,
            progress: progress,
          ),
          onError: (Object error) => problem = _explain(error),
          onDone: () async {
            _download = null;
            await check();
            if (ref.mounted && problem != null) {
              state = VoiceState(setup: state.setup, error: problem);
            }
          },
        );
  }

  Future<void> cancel() async {
    await _download?.cancel();
    _download = null;
    await check();
  }

  static const _samples = {
    VideoLanguage.tr:
        'Merhaba! Ben videolarını seslendireceğim. Nasıl, beğendin mi?',
    VideoLanguage.en:
        'Hi! I will be the voice of your videos. So, how do I sound?',
  };

  Future<void> playSample() async {
    if (state.isSpeaking) return;
    state = VoiceState(setup: state.setup, isSpeaking: true);
    String? problem;
    final language = L10n.current.localeName == 'tr'
        ? VideoLanguage.tr
        : VideoLanguage.en;
    try {
      final file = p.join(Directory.systemTemp.path, 'reji-voice-sample.wav');
      await ref
          .read(naturalVoiceServiceProvider)
          .speak(
            _samples[language]!,
            language,
            file,
            character:
                (await ref.read(settingsProvider.notifier).saved).character,
          );
      if (!ref.mounted) return;
      await (_player ??= Player()).open(Media(Uri.file(file).toString()));
    } on ProgramException catch (error) {
      problem = _explain(error);
    } on IOException catch (error) {
      problem = _explain(error);
    }
    if (ref.mounted) state = VoiceState(setup: state.setup, error: problem);
  }

  String _explain(Object error) => L10n.current.settingsVoiceFailed(
    error is ProgramException ? error.message : '$error',
  );
}
