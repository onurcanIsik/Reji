import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart';
import 'package:reji/core/models/timeline.dart';
import 'package:reji/core/models/video_brief.dart';
import 'package:reji/features/export/services/i_render_service.dart';
import 'package:reji/features/export/services/render_service.dart';
import 'package:reji/features/production/repo/production_provider.dart';
import 'package:reji/features/production/services/i_music_service.dart';
import 'package:reji/features/production/services/i_voice_service.dart';

class FakeRender implements IRenderService {
  final jobs = <RenderJob>[];
  final frames = <double>[];
  final saved = <String>[];
  final sizes = <(int, int)>[];
  Object? error;
  Duration length = const Duration(seconds: 2);
  bool isStopped = false;

  Override get asOverride => renderServiceProvider.overrideWithValue(this);

  @override
  Stream<double> render(RenderJob job) async* {
    jobs.add(job);
    yield 0.5;
    if (error case final error?) throw error;
    yield 1;
  }

  @override
  Future<void> makeSheet(String video, String output) async {}

  @override
  Future<void> grabFrame(String video, double second, String output) async =>
      frames.add(second);

  @override
  Future<void> saveOpaque(
    Uint8List pixels,
    int width,
    int height,
    String output,
  ) async {
    saved.add(output);
    sizes.add((width, height));
    await File(output).create(recursive: true);
  }

  @override
  Future<Duration?> measure(String path) async => length;

  @override
  void stopAll() => isStopped = true;
}

class FakeSound implements INaturalVoiceService, IMusicService {
  bool isNaturalInstalled = false;
  final spoken = <String>[];
  final moods = <MusicMood>[];

  List<Override> get asOverrides => [
    voiceServiceProvider.overrideWithValue(this),
    naturalVoiceServiceProvider.overrideWithValue(this),
    musicServiceProvider.overrideWithValue(this),
    transitionSoundsProvider.overrideWith((_) => const {}),
  ];

  @override
  Future<void> speak(
    String text,
    VideoLanguage language,
    String output, {
    VoiceCharacter character = VoiceCharacter.defne,
  }) async {
    spoken.add(text);
    await File(output).create(recursive: true);
  }

  @override
  Future<void> compose(MusicMood mood, String output) async => moods.add(mood);

  @override
  Future<void> makeEffect(TransitionKind kind, String output) async {}

  @override
  Future<bool> get isSupported async => true;

  @override
  Future<bool> get hasTools async => true;

  @override
  Future<bool> get isInstalled async => isNaturalInstalled;

  @override
  Stream<double> install() async* {
    yield 0.5;
    isNaturalInstalled = true;
    yield 1;
  }

  @override
  void stop() {}
}
